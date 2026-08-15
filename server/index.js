import express from "express";
import fs from "node:fs";
import { openDb, DB_PATH } from "./db.js";

if (!fs.existsSync(DB_PATH)) {
  console.error("Database not found. Run `npm run seed` first.");
  process.exit(1);
}

const db = openDb();
const app = express();
app.use(express.json());

const GUEST = "guest";
const parse = (json) => JSON.parse(json ?? "[]");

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

function storyProgress(storyId) {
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
    .get(GUEST, storyId);
  const last = db
    .prepare(
      "SELECT chapter_id FROM last_read WHERE user_id = ? AND story_id = ?",
    )
    .get(GUEST, storyId);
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

function recordReadingDay(now) {
  db.prepare(
    "INSERT OR IGNORE INTO reading_days (user_id, day) VALUES (?, ?)",
  ).run(GUEST, now.slice(0, 10));
}

function toCharacter(row) {
  return {
    id: row.id,
    name: row.name,
    aliases: parse(row.aliases),
    role: row.role,
    dharma: row.dharma,
    bio: row.bio,
    relatedCharacterIds: parse(row.related_character_ids),
  };
}

app.get("/api/stories", (_req, res) => {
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
    rows.map((row) => ({ ...toStory(row), progress: storyProgress(row.id) })),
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
        .get(GUEST, c.id);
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
    progress: storyProgress(row.id),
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
app.get("/api/journey", (_req, res) => {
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
    .all(GUEST);

  const lastReadByStory = new Map(
    db
      .prepare("SELECT story_id, chapter_id FROM last_read WHERE user_id = ?")
      .all(GUEST)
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
      .get(GUEST, monthStart).n,
  );

  res.json({
    summary: { storiesCompleted, storiesInProgress, chaptersRead, daysThisMonth },
    epics,
  });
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

  const related = character.relatedCharacterIds
    .map((id) => db.prepare("SELECT * FROM characters WHERE id = ?").get(id))
    .filter(Boolean)
    .map(toCharacter);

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
  ).run(GUEST, chapter.id, now);
  db.prepare(
    `INSERT INTO last_read (user_id, story_id, chapter_id, updated_at)
     VALUES (?, ?, ?, ?)
     ON CONFLICT(user_id, story_id)
     DO UPDATE SET chapter_id = excluded.chapter_id, updated_at = excluded.updated_at`,
  ).run(GUEST, chapter.story_id, chapter.id, now);
  recordReadingDay(now);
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
  ).run(GUEST, chapter.id, now, now);
  recordReadingDay(now);
  res.json({ ok: true });
});

const PORT = process.env.PORT ?? 3001;
app.listen(PORT, () => {
  console.log(`enlightend API listening on http://localhost:${PORT}`);
});
