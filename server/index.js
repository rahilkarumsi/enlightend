import express from "express";
import fs from "node:fs";
import { randomUUID } from "node:crypto";
import { openDb, DB_PATH } from "./db.js";
import {
  hashPassword,
  verifyPassword,
  createSession,
  setSessionCookie,
  clearSessionCookie,
  parseCookies,
  requireAuth,
  toPublicUser,
  SESSION_COOKIE,
} from "./auth.js";
import {
  checkRateLimit,
  buildCatalogIndex,
  findRelevantContent,
  buildSystemPrompt,
  callClaude,
} from "./chat.js";
import { SADHANA_PATHS } from "./sadhana.js";

// Optional — the app runs fine without a .env file; the chat endpoint
// just reports itself as unconfigured until ANTHROPIC_API_KEY is set.
try {
  process.loadEnvFile();
} catch {
  // no .env file present
}

if (!fs.existsSync(DB_PATH)) {
  console.error("Database not found. Run `npm run seed` first.");
  process.exit(1);
}

const db = openDb();
const app = express();
app.use(express.json());

const parse = (json) => JSON.parse(json ?? "[]");
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const AVATARS = ["🪔", "🕉️", "🙏", "📿", "🌸", "🦚", "🐚", "🌙"];

// Fixed display order for epics/collections — "epic" is free text in the DB
// (so adding a new collection is just a content change), but the reading
// experience wants a deliberate order rather than alphabetical.
const EPIC_ORDER = [
  "Ramayana",
  "Mahabharata",
  "Krishna",
  "Shiva",
  "Devi",
  "Sages & Devotees",
];
const epicRank = (epic) => {
  const i = EPIC_ORDER.indexOf(epic);
  return i === -1 ? EPIC_ORDER.length : i;
};

function storyProgress(userId, storyId) {
  const totals = db
    .prepare(
      `SELECT
         COUNT(*) AS total,
         SUM(CASE WHEN rp.opened_at IS NOT NULL THEN 1 ELSE 0 END) AS opened,
         SUM(CASE WHEN rp.completed_at IS NOT NULL THEN 1 ELSE 0 END) AS completed
       FROM chapters c
       LEFT JOIN reading_progress rp
         ON rp.chapter_id = c.id AND rp.user_id = ?
       WHERE c.story_id = ?`,
    )
    .get(userId, storyId);
  const last = db
    .prepare(
      "SELECT chapter_id FROM last_read WHERE user_id = ? AND story_id = ?",
    )
    .get(userId, storyId);
  return {
    totalChapters: Number(totals.total),
    openedChapters: Number(totals.opened ?? 0),
    completedChapters: Number(totals.completed ?? 0),
    lastReadChapterId: last?.chapter_id ?? null,
  };
}

function toStory(row) {
  return {
    id: row.id,
    title: row.title,
    epic: row.epic,
    section: row.section,
    sourceAttribution: row.source_attribution,
    sequence: Number(row.sequence),
    description: row.description,
    contentStatus: row.content_status,
    reviewFlag: row.review_flag ?? null,
  };
}

function recordReadingDay(userId, now) {
  db.prepare(
    "INSERT OR IGNORE INTO reading_days (user_id, day) VALUES (?, ?)",
  ).run(userId, now.slice(0, 10));
}

// Reduces a user's quiz attempts down to one summary per story: best score
// seen, how many times they've tried, and when they last tried. Attempt
// volume per user is small, so a plain JS reduction is clearer than
// leaning on SQLite's bare-column MAX() behavior across two aggregates.
function quizAttemptsSummary(userId) {
  const rows = db
    .prepare("SELECT * FROM quiz_attempts WHERE user_id = ?")
    .all(userId);
  const byStory = new Map();
  for (const row of rows) {
    const cur = byStory.get(row.story_id) ?? {
      bestScore: null,
      bestTotal: null,
      attemptsCount: 0,
      lastAttemptAt: null,
    };
    cur.attemptsCount += 1;
    if (cur.bestScore === null || row.score > cur.bestScore) {
      cur.bestScore = row.score;
      cur.bestTotal = row.total;
    }
    if (cur.lastAttemptAt === null || row.completed_at > cur.lastAttemptAt) {
      cur.lastAttemptAt = row.completed_at;
    }
    byStory.set(row.story_id, cur);
  }
  return byStory;
}

function toCharacter(row) {
  return {
    id: row.id,
    name: row.name,
    aliases: parse(row.aliases),
    role: row.role,
    dharma: row.dharma,
    bio: row.bio,
    relations: parse(row.relations),
  };
}

// ---------- Auth ----------
// Signup and login are the only public data routes; everything else is
// gated by requireAuth below. Passwords are hashed with scrypt (Node's
// built-in, no dependency) — never stored or logged in plain text.

app.post("/api/auth/signup", (req, res) => {
  const email = String(req.body?.email ?? "").trim().toLowerCase();
  const password = String(req.body?.password ?? "");
  const displayName = String(req.body?.displayName ?? "").trim();

  if (!EMAIL_RE.test(email)) {
    return res.status(400).json({ error: "Enter a valid email address" });
  }
  if (password.length < 8) {
    return res.status(400).json({ error: "Password must be at least 8 characters" });
  }
  if (!displayName) {
    return res.status(400).json({ error: "Enter a name" });
  }
  if (db.prepare("SELECT 1 FROM users WHERE email = ?").get(email)) {
    return res.status(409).json({ error: "An account with this email already exists" });
  }

  const { salt, hash } = hashPassword(password);
  const id = randomUUID();
  const now = new Date().toISOString();
  const avatar = AVATARS[Math.floor(Math.random() * AVATARS.length)];
  db.prepare(
    `INSERT INTO users (id, email, password_hash, password_salt, display_name, avatar, theme, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
  ).run(id, email, hash, salt, displayName, avatar, "light", now);

  const { token, expires } = createSession(db, id);
  setSessionCookie(res, token, expires);
  const user = db.prepare("SELECT * FROM users WHERE id = ?").get(id);
  res.status(201).json({ user: toPublicUser(user) });
});

app.post("/api/auth/login", (req, res) => {
  const email = String(req.body?.email ?? "").trim().toLowerCase();
  const password = String(req.body?.password ?? "");

  const row = db.prepare("SELECT * FROM users WHERE email = ?").get(email);
  if (!row || !verifyPassword(password, row.password_salt, row.password_hash)) {
    return res.status(401).json({ error: "Invalid email or password" });
  }

  const { token, expires } = createSession(db, row.id);
  setSessionCookie(res, token, expires);
  res.json({ user: toPublicUser(row) });
});

app.post("/api/auth/logout", (req, res) => {
  const cookies = parseCookies(req.headers.cookie);
  const token = cookies[SESSION_COOKIE];
  if (token) db.prepare("DELETE FROM sessions WHERE token = ?").run(token);
  clearSessionCookie(res);
  res.json({ ok: true });
});

// Everything below requires a valid session.
app.use(requireAuth(db));

app.get("/api/auth/me", (req, res) => {
  res.json({ user: toPublicUser(req.user) });
});

app.patch("/api/auth/me", (req, res) => {
  const updates = {};
  if (req.body?.displayName !== undefined) {
    const displayName = String(req.body.displayName).trim();
    if (!displayName) return res.status(400).json({ error: "Enter a name" });
    updates.display_name = displayName;
  }
  if (req.body?.avatar !== undefined) {
    const avatar = String(req.body.avatar).trim();
    if (!avatar || [...avatar].length > 4) {
      return res.status(400).json({ error: "Invalid avatar" });
    }
    updates.avatar = avatar;
  }
  if (req.body?.theme !== undefined) {
    const theme = String(req.body.theme);
    if (theme !== "light" && theme !== "dark") {
      return res.status(400).json({ error: "Invalid theme" });
    }
    updates.theme = theme;
  }
  if (req.body?.textSize !== undefined) {
    const textSize = String(req.body.textSize);
    if (!["small", "medium", "large"].includes(textSize)) {
      return res.status(400).json({ error: "Invalid text size" });
    }
    updates.text_size = textSize;
  }
  const keys = Object.keys(updates);
  if (keys.length === 0) {
    return res.json({ user: toPublicUser(req.user) });
  }
  db.prepare(
    `UPDATE users SET ${keys.map((k) => `${k} = ?`).join(", ")} WHERE id = ?`,
  ).run(...keys.map((k) => updates[k]), req.user.id);
  const updated = db.prepare("SELECT * FROM users WHERE id = ?").get(req.user.id);
  res.json({ user: toPublicUser(updated) });
});

app.post("/api/auth/change-password", (req, res) => {
  const currentPassword = String(req.body?.currentPassword ?? "");
  const newPassword = String(req.body?.newPassword ?? "");
  if (!verifyPassword(currentPassword, req.user.password_salt, req.user.password_hash)) {
    return res.status(401).json({ error: "Current password is incorrect" });
  }
  if (newPassword.length < 8) {
    return res.status(400).json({ error: "New password must be at least 8 characters" });
  }
  const { salt, hash } = hashPassword(newPassword);
  db.prepare("UPDATE users SET password_hash = ?, password_salt = ? WHERE id = ?").run(
    hash,
    salt,
    req.user.id,
  );
  res.json({ ok: true });
});

app.get("/api/stories", (req, res) => {
  // `sequence` is only unique within a section, so order by section first —
  // then bring epics into the app's fixed reading order (JS sort is stable,
  // so the SQL-provided section/sequence order survives within each epic).
  const rows = db
    .prepare(
      "SELECT * FROM stories ORDER BY epic, section_sequence, sequence",
    )
    .all();
  rows.sort((a, b) => epicRank(a.epic) - epicRank(b.epic));
  res.json(
    rows.map((row) => ({
      ...toStory(row),
      progress: storyProgress(req.user.id, row.id),
    })),
  );
});

app.get("/api/stories/:id", (req, res) => {
  const row = db
    .prepare("SELECT * FROM stories WHERE id = ?")
    .get(req.params.id);
  if (!row) return res.status(404).json({ error: "Story not found" });

  const chapters = db
    .prepare(
      "SELECT id, title, sequence FROM chapters WHERE story_id = ? ORDER BY sequence",
    )
    .all(row.id)
    .map((c) => {
      const rp = db
        .prepare(
          "SELECT opened_at, completed_at FROM reading_progress WHERE user_id = ? AND chapter_id = ?",
        )
        .get(req.user.id, c.id);
      return {
        id: c.id,
        title: c.title,
        sequence: Number(c.sequence),
        opened: Boolean(rp?.opened_at),
        completed: Boolean(rp?.completed_at),
      };
    });

  const characters = db
    .prepare(
      `SELECT ch.* FROM characters ch
       JOIN story_characters sc ON sc.character_id = ch.id
       WHERE sc.story_id = ? ORDER BY ch.name`,
    )
    .all(row.id)
    .map(toCharacter);

  res.json({
    ...toStory(row),
    chapters,
    characters,
    progress: storyProgress(req.user.id, row.id),
  });
});

app.get("/api/chapters/:id", (req, res) => {
  const row = db
    .prepare("SELECT * FROM chapters WHERE id = ?")
    .get(req.params.id);
  if (!row) return res.status(404).json({ error: "Chapter not found" });

  const story = db
    .prepare("SELECT * FROM stories WHERE id = ?")
    .get(row.story_id);
  const sibling = (offset) =>
    db
      .prepare(
        "SELECT id, title FROM chapters WHERE story_id = ? AND sequence = ?",
      )
      .get(row.story_id, Number(row.sequence) + offset) ?? null;

  // Characters in this story, so the reader can link names in the text.
  const characters = db
    .prepare(
      `SELECT ch.id, ch.name, ch.aliases FROM characters ch
       JOIN story_characters sc ON sc.character_id = ch.id
       WHERE sc.story_id = ?`,
    )
    .all(row.story_id)
    .map((c) => ({ id: c.id, name: c.name, aliases: parse(c.aliases) }));

  res.json({
    id: row.id,
    storyId: row.story_id,
    title: row.title,
    sequence: Number(row.sequence),
    recap: row.recap ?? null,
    body: row.body,
    significance: row.significance,
    story: toStory(story),
    prev: sibling(-1),
    next: sibling(1),
    characters,
  });
});

// Hierarchical progress view: epic -> section -> stories, one aggregate
// query over all stories so it stays cheap as the library grows.
app.get("/api/journey", (req, res) => {
  const rows = db
    .prepare(
      `SELECT s.id, s.title, s.epic, s.section, s.section_sequence, s.sequence,
              COUNT(c.id) AS total,
              SUM(CASE WHEN rp.opened_at IS NOT NULL THEN 1 ELSE 0 END) AS opened,
              SUM(CASE WHEN rp.completed_at IS NOT NULL THEN 1 ELSE 0 END) AS completed
       FROM stories s
       LEFT JOIN chapters c ON c.story_id = s.id
       LEFT JOIN reading_progress rp
         ON rp.chapter_id = c.id AND rp.user_id = ?
       GROUP BY s.id
       ORDER BY s.epic, s.section_sequence, s.sequence`,
    )
    .all(req.user.id);

  const lastReadByStory = new Map(
    db
      .prepare("SELECT story_id, chapter_id FROM last_read WHERE user_id = ?")
      .all(req.user.id)
      .map((r) => [r.story_id, r.chapter_id]),
  );

  const epics = [];
  let storiesCompleted = 0;
  let storiesInProgress = 0;
  let chaptersRead = 0;

  for (const row of rows) {
    const total = Number(row.total);
    const opened = Number(row.opened ?? 0);
    const completed = Number(row.completed ?? 0);
    // A story with no chapters yet hasn't been written — "planned," not
    // "unread." Keeps the Journey view honest as the catalog grows ahead
    // of content.
    const state =
      total === 0
        ? "planned"
        : completed >= total
          ? "completed"
          : opened > 0
            ? "in_progress"
            : "unread";
    if (state === "completed") storiesCompleted++;
    if (state === "in_progress") storiesInProgress++;
    chaptersRead += completed;

    let epic = epics.at(-1);
    if (!epic || epic.epic !== row.epic) {
      epic = { epic: row.epic, sections: [] };
      epics.push(epic);
    }
    let section = epic.sections.at(-1);
    if (!section || section.section !== row.section) {
      section = { section: row.section, stories: [] };
      epic.sections.push(section);
    }
    section.stories.push({
      id: row.id,
      title: row.title,
      sequence: Number(row.sequence),
      totalChapters: total,
      completedChapters: completed,
      state,
      lastReadChapterId: lastReadByStory.get(row.id) ?? null,
    });
  }

  epics.sort((a, b) => epicRank(a.epic) - epicRank(b.epic));

  const monthStart = new Date().toISOString().slice(0, 8) + "01";
  const daysThisMonth = Number(
    db
      .prepare(
        "SELECT COUNT(*) AS n FROM reading_days WHERE user_id = ? AND day >= ?",
      )
      .get(req.user.id, monthStart).n,
  );

  res.json({
    summary: { storiesCompleted, storiesInProgress, chaptersRead, daysThisMonth },
    epics,
  });
});

// ---------- Engagement flame ----------
// A single ambient number, not a streak dashboard: PRODUCT.md's anti-
// reference explicitly rules out badges/streak counters ("this isn't
// Duolingo for scripture"), so this stays a lone 0..1 intensity with no
// exposed day-count, quiz-count, or level number attached — clients turn
// it into a bigger, warmer flame, nothing else. Reading days already
// requires an explicit chapter open/complete, and quiz attempts require
// finishing a quiz, so all three inputs reflect real engagement, not
// just app opens.
function computeFlameIntensity(userId) {
  const chaptersCompleted = Number(
    db
      .prepare(
        "SELECT COUNT(*) AS n FROM reading_progress WHERE user_id = ? AND completed_at IS NOT NULL",
      )
      .get(userId).n,
  );
  const daysActive = Number(
    db.prepare("SELECT COUNT(*) AS n FROM reading_days WHERE user_id = ?").get(userId).n,
  );
  const quizzesTaken = Number(
    db.prepare("SELECT COUNT(*) AS n FROM quiz_attempts WHERE user_id = ?").get(userId).n,
  );
  // Days and quizzes are weighted above raw chapter count since they're
  // more deliberate signals (returning on a separate day, finishing a
  // whole quiz) than passively finishing whatever chapter is next.
  const points = chaptersCompleted * 2 + daysActive * 3 + quizzesTaken * 6;
  // Asymptotic rather than capped: intensity keeps inching toward 1 with
  // continued reading instead of hitting a hard "maxed out" ceiling,
  // which fits a practice that's meant to deepen indefinitely rather
  // than a game that's meant to be beaten.
  return 1 - Math.exp(-points / 60);
}

app.get("/api/flame", (req, res) => {
  res.json({ intensity: computeFlameIntensity(req.user.id) });
});

// ---------- Quizzes ----------
// Comprehension quizzes exist only for stories that have been written —
// a story with no quiz_questions rows simply doesn't appear in this list
// yet, the same "planned" honesty the Journey view applies to chapters.

app.get("/api/quizzes", (req, res) => {
  const rows = db
    .prepare(
      `SELECT s.id, s.title, s.epic, s.section, s.section_sequence, s.sequence,
              COUNT(qq.id) AS questionCount
       FROM stories s
       JOIN quiz_questions qq ON qq.story_id = s.id
       GROUP BY s.id
       ORDER BY s.epic, s.section_sequence, s.sequence`,
    )
    .all();
  rows.sort((a, b) => epicRank(a.epic) - epicRank(b.epic));

  const summary = quizAttemptsSummary(req.user.id);

  res.json(
    rows.map((row) => {
      const s = summary.get(row.id);
      return {
        storyId: row.id,
        title: row.title,
        epic: row.epic,
        section: row.section,
        sequence: Number(row.sequence),
        questionCount: Number(row.questionCount),
        attemptsCount: s?.attemptsCount ?? 0,
        bestScore: s?.bestScore ?? null,
        bestTotal: s?.bestTotal ?? null,
        lastAttemptAt: s?.lastAttemptAt ?? null,
      };
    }),
  );
});

app.get("/api/quizzes/:storyId", (req, res) => {
  const story = db
    .prepare("SELECT * FROM stories WHERE id = ?")
    .get(req.params.storyId);
  if (!story) return res.status(404).json({ error: "Story not found" });

  const questionRows = db
    .prepare(
      "SELECT * FROM quiz_questions WHERE story_id = ? ORDER BY sequence",
    )
    .all(story.id);
  if (questionRows.length === 0) {
    return res.status(404).json({ error: "No quiz for this story yet" });
  }

  const summary = quizAttemptsSummary(req.user.id).get(story.id);

  // This is a personal comprehension check, not a proctored exam — the
  // correct answer and explanation are sent up front so "check answer"
  // can reveal instantly per question, with no extra round trip.
  res.json({
    storyId: story.id,
    title: story.title,
    epic: story.epic,
    section: story.section,
    sourceAttribution: story.source_attribution,
    reviewFlag: story.review_flag ?? null,
    questions: questionRows.map((q) => ({
      id: q.id,
      sequence: Number(q.sequence),
      prompt: q.prompt,
      choices: parse(q.choices),
      correctIndex: q.correct_index,
      explanation: q.explanation,
    })),
    attemptsCount: summary?.attemptsCount ?? 0,
    bestScore: summary?.bestScore ?? null,
    bestTotal: summary?.bestTotal ?? null,
  });
});

app.post("/api/quizzes/:storyId/attempt", (req, res) => {
  const story = db
    .prepare("SELECT id FROM stories WHERE id = ?")
    .get(req.params.storyId);
  if (!story) return res.status(404).json({ error: "Story not found" });

  const questionRows = db
    .prepare("SELECT * FROM quiz_questions WHERE story_id = ? ORDER BY sequence")
    .all(story.id);
  if (questionRows.length === 0) {
    return res.status(404).json({ error: "No quiz for this story yet" });
  }

  // Score is recomputed server-side from the stored answer key rather than
  // trusting a client-sent score, since attempts feed the persisted "best
  // score" a user sees on their next visit.
  const answers = Array.isArray(req.body?.answers) ? req.body.answers : [];
  const answerByQuestionId = new Map(
    answers.map((a) => [a?.questionId, a?.choiceIndex]),
  );
  let score = 0;
  for (const q of questionRows) {
    if (answerByQuestionId.get(q.id) === q.correct_index) score++;
  }

  const now = new Date().toISOString();
  db.prepare(
    `INSERT INTO quiz_attempts (id, user_id, story_id, score, total, completed_at)
     VALUES (?, ?, ?, ?, ?, ?)`,
  ).run(randomUUID(), req.user.id, story.id, score, questionRows.length, now);

  res.json({ score, total: questionRows.length });
});

app.get("/api/characters", (_req, res) => {
  const rows = db.prepare("SELECT * FROM characters ORDER BY name").all();
  res.json(rows.map(toCharacter));
});

app.get("/api/characters/:id", (req, res) => {
  const row = db
    .prepare("SELECT * FROM characters WHERE id = ?")
    .get(req.params.id);
  if (!row) return res.status(404).json({ error: "Character not found" });

  const character = toCharacter(row);
  const stories = db
    .prepare(
      `SELECT s.* FROM stories s
       JOIN story_characters sc ON sc.story_id = s.id
       WHERE sc.character_id = ? ORDER BY s.sequence`,
    )
    .all(row.id)
    .map(toStory);

  const related = character.relations
    .map((rel) => {
      const relatedRow = db.prepare("SELECT * FROM characters WHERE id = ?").get(rel.id);
      if (!relatedRow) return null;
      return { ...toCharacter(relatedRow), as: rel.as, kind: rel.kind };
    })
    .filter(Boolean);

  res.json({ ...character, stories, relatedCharacters: related });
});

function requireChapter(req, res) {
  const chapterId = req.body?.chapterId;
  if (!chapterId) {
    res.status(400).json({ error: "chapterId is required" });
    return null;
  }
  const chapter = db
    .prepare("SELECT id, story_id FROM chapters WHERE id = ?")
    .get(chapterId);
  if (!chapter) {
    res.status(404).json({ error: "Chapter not found" });
    return null;
  }
  return chapter;
}

app.post("/api/progress/opened", (req, res) => {
  const chapter = requireChapter(req, res);
  if (!chapter) return;
  const now = new Date().toISOString();
  db.prepare(
    `INSERT INTO reading_progress (user_id, chapter_id, opened_at)
     VALUES (?, ?, ?)
     ON CONFLICT(user_id, chapter_id)
     DO UPDATE SET opened_at = COALESCE(opened_at, excluded.opened_at)`,
  ).run(req.user.id, chapter.id, now);
  db.prepare(
    `INSERT INTO last_read (user_id, story_id, chapter_id, updated_at)
     VALUES (?, ?, ?, ?)
     ON CONFLICT(user_id, story_id)
     DO UPDATE SET chapter_id = excluded.chapter_id, updated_at = excluded.updated_at`,
  ).run(req.user.id, chapter.story_id, chapter.id, now);
  recordReadingDay(req.user.id, now);
  res.json({ ok: true });
});

app.post("/api/progress/completed", (req, res) => {
  const chapter = requireChapter(req, res);
  if (!chapter) return;
  const now = new Date().toISOString();
  db.prepare(
    `INSERT INTO reading_progress (user_id, chapter_id, opened_at, completed_at)
     VALUES (?, ?, ?, ?)
     ON CONFLICT(user_id, chapter_id)
     DO UPDATE SET
       opened_at = COALESCE(opened_at, excluded.opened_at),
       completed_at = COALESCE(completed_at, excluded.completed_at)`,
  ).run(req.user.id, chapter.id, now, now);
  recordReadingDay(req.user.id, now);
  res.json({ ok: true });
});

// ---------- Dharmic Reflections & Journal ----------
app.get("/api/reflections", (req, res) => {
  const rows = db
    .prepare(
      `SELECT r.id, r.chapter_id, r.story_id, r.prompt, r.body, r.created_at, r.updated_at,
              c.title AS chapter_title, c.sequence AS chapter_sequence,
              s.title AS story_title, s.epic
       FROM reflections r
       JOIN chapters c ON c.id = r.chapter_id
       JOIN stories s ON s.id = r.story_id
       WHERE r.user_id = ?
       ORDER BY r.updated_at DESC`,
    )
    .all(req.user.id);

  res.json(
    rows.map((row) => ({
      id: row.id,
      chapterId: row.chapter_id,
      storyId: row.story_id,
      prompt: row.prompt,
      body: row.body,
      createdAt: row.created_at,
      updatedAt: row.updated_at,
      chapterTitle: row.chapter_title,
      chapterSequence: Number(row.chapter_sequence),
      storyTitle: row.story_title,
      epic: row.epic,
    })),
  );
});

app.get("/api/reflections/:chapterId", (req, res) => {
  const row = db
    .prepare(
      `SELECT r.id, r.chapter_id, r.story_id, r.prompt, r.body, r.created_at, r.updated_at,
              c.title AS chapter_title, c.sequence AS chapter_sequence,
              s.title AS story_title, s.epic
       FROM reflections r
       JOIN chapters c ON c.id = r.chapter_id
       JOIN stories s ON s.id = r.story_id
       WHERE r.user_id = ? AND r.chapter_id = ?`,
    )
    .get(req.user.id, req.params.chapterId);

  if (!row) return res.status(404).json({ error: "Reflection not found" });

  res.json({
    id: row.id,
    chapterId: row.chapter_id,
    storyId: row.story_id,
    prompt: row.prompt,
    body: row.body,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    chapterTitle: row.chapter_title,
    chapterSequence: Number(row.chapter_sequence),
    storyTitle: row.story_title,
    epic: row.epic,
  });
});

app.put("/api/reflections/:chapterId", (req, res) => {
  const chapter = db
    .prepare("SELECT id, story_id FROM chapters WHERE id = ?")
    .get(req.params.chapterId);
  if (!chapter) return res.status(404).json({ error: "Chapter not found" });

  const body = String(req.body?.body ?? "").trim();
  const prompt = String(req.body?.prompt ?? "").trim();
  if (!body) return res.status(400).json({ error: "Reflection text cannot be empty" });

  const now = new Date().toISOString();
  const id = randomUUID();

  db.prepare(
    `INSERT INTO reflections (id, user_id, chapter_id, story_id, prompt, body, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)
     ON CONFLICT(user_id, chapter_id)
     DO UPDATE SET prompt = excluded.prompt, body = excluded.body, updated_at = excluded.updated_at`,
  ).run(id, req.user.id, chapter.id, chapter.story_id, prompt, body, now, now);

  const saved = db
    .prepare("SELECT * FROM reflections WHERE user_id = ? AND chapter_id = ?")
    .get(req.user.id, chapter.id);

  res.json({
    id: saved.id,
    chapterId: saved.chapter_id,
    storyId: saved.story_id,
    prompt: saved.prompt,
    body: saved.body,
    createdAt: saved.created_at,
    updatedAt: saved.updated_at,
  });
});

app.delete("/api/reflections/:chapterId", (req, res) => {
  db.prepare("DELETE FROM reflections WHERE user_id = ? AND chapter_id = ?").run(
    req.user.id,
    req.params.chapterId,
  );
  res.json({ ok: true });
});

// ---------- Thematic Sadhana Paths ----------
app.get("/api/sadhana", (req, res) => {
  const enrichedPaths = SADHANA_PATHS.map((path) => {
    const enrichedDays = path.days.map((day) => {
      const rp = db
        .prepare(
          "SELECT completed_at FROM reading_progress WHERE user_id = ? AND chapter_id = ?",
        )
        .get(req.user.id, day.chapterId);
      return {
        ...day,
        isCompleted: Boolean(rp?.completed_at),
      };
    });

    const completedDays = enrichedDays.filter((d) => d.isCompleted).length;
    const isCompleted = completedDays === enrichedDays.length;
    const currentDay = Math.min(enrichedDays.length, completedDays + 1);

    return {
      id: path.id,
      title: path.title,
      subtitle: path.subtitle,
      description: path.description,
      theme: path.theme,
      mandalaSymbol: path.mandalaSymbol,
      durationDays: path.durationDays,
      completedDays,
      isCompleted,
      currentDay,
      days: enrichedDays,
    };
  });

  res.json(enrichedPaths);
});

app.get("/api/sadhana/:id", (req, res) => {
  const path = SADHANA_PATHS.find((p) => p.id === req.params.id);
  if (!path) return res.status(404).json({ error: "Sadhana path not found" });

  const enrichedDays = path.days.map((day) => {
    const rp = db
      .prepare(
        "SELECT completed_at FROM reading_progress WHERE user_id = ? AND chapter_id = ?",
      )
      .get(req.user.id, day.chapterId);
    return {
      ...day,
      isCompleted: Boolean(rp?.completed_at),
    };
  });

  const completedDays = enrichedDays.filter((d) => d.isCompleted).length;
  const isCompleted = completedDays === enrichedDays.length;
  const currentDay = Math.min(enrichedDays.length, completedDays + 1);

  res.json({
    id: path.id,
    title: path.title,
    subtitle: path.subtitle,
    description: path.description,
    theme: path.theme,
    mandalaSymbol: path.mandalaSymbol,
    durationDays: path.durationDays,
    completedDays,
    isCompleted,
    currentDay,
    days: enrichedDays,
  });
});

// ---------- Chat ----------
// A lightweight assistant grounded in the app's own catalog and written
// chapters (see chat.js). No conversation history is persisted server
// side — the client holds it and resends it each turn, so it resets on
// a full page reload, same as any other in-memory UI state in this app.

const MAX_CHAT_MESSAGES = 20;
const MAX_MESSAGE_LENGTH = 4000;

app.post("/api/chat", async (req, res) => {
  const incoming = Array.isArray(req.body?.messages) ? req.body.messages : [];
  const messages = incoming
    .filter(
      (m) =>
        (m?.role === "user" || m?.role === "assistant") &&
        typeof m?.content === "string" &&
        m.content.trim(),
    )
    .slice(-MAX_CHAT_MESSAGES)
    .map((m) => ({ role: m.role, content: m.content.slice(0, MAX_MESSAGE_LENGTH) }));

  const lastUser = [...messages].reverse().find((m) => m.role === "user");
  if (!lastUser) {
    return res.status(400).json({ error: "Ask a question first." });
  }

  if (!checkRateLimit(req.user.id)) {
    return res.status(429).json({
      error:
        "You've asked a lot of questions this hour — take a short reading break and try again soon.",
    });
  }

  const totalStories = db.prepare("SELECT COUNT(*) AS n FROM stories").get().n;
  const writtenStories = db
    .prepare("SELECT COUNT(*) AS n FROM stories WHERE content_status != 'planned'")
    .get().n;

  const system = buildSystemPrompt({
    catalogIndex: buildCatalogIndex(db),
    relevantContent: findRelevantContent(db, lastUser.content),
    displayName: req.user.display_name,
    totalStories,
    writtenStories,
  });

  try {
    const reply = await callClaude({ system, messages });
    res.json({ message: { role: "assistant", content: reply } });
  } catch (err) {
    const status = err.code === "NOT_CONFIGURED" ? 503 : 502;
    res.status(status).json({ error: err.message });
  }
});

const PORT = process.env.PORT ?? 3001;
app.listen(PORT, () => {
  console.log(`enlightend API listening on http://localhost:${PORT}`);
});
