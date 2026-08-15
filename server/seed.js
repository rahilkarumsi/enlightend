import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { openDb, DB_PATH, SCHEMA } from "./db.js";
import { characters } from "./content/characters.js";
import { catalog } from "./content/catalog/index.js";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const STORIES_DIR = path.join(__dirname, "content", "stories");
const QUIZZES_DIR = path.join(__dirname, "content", "quizzes");

// Load every written content module (server/content/stories/*.js). Each one
// exports { id, chapters }. The catalog (server/content/catalog/) is the
// single source of truth for story metadata (title, epic, section,
// description, ...); a content module supplies ONLY chapters for the
// catalog entry with the matching id. A catalog entry with no matching
// module is simply seeded with zero chapters — a story the app knows about
// but hasn't written yet ("planned").
async function loadContentModules() {
  const files = fs
    .readdirSync(STORIES_DIR)
    .filter((f) => f.endsWith(".js"))
    .sort();
  const byId = new Map();
  for (const file of files) {
    const mod = await import(pathToFileURL(path.join(STORIES_DIR, file)).href);
    // Supports two module shapes: new modules export { id, chapters }
    // directly; the original 8 modules export { story: { id, ... },
    // chapters } — their extra story metadata is simply ignored, since the
    // catalog is authoritative for metadata.
    const id = mod.default.id ?? mod.default.story?.id;
    const { chapters } = mod.default;
    if (!id) {
      throw new Error(`Content module ${file} has no id (checked .id and .story.id)`);
    }
    if (byId.has(id)) {
      throw new Error(`Duplicate content module id "${id}" (${file})`);
    }
    byId.set(id, chapters);
  }
  return byId;
}

// Loads every quiz module (server/content/quizzes/*.js). Each one exports
// { storyId, questions }, a comprehension quiz keyed to a written story's
// catalog id — the same "content module, catalog is authoritative for
// metadata" pattern as the story chapters above. A story with no matching
// quiz module simply has no quiz yet, the same way an unwritten story has
// no chapters yet.
async function loadQuizModules() {
  const files = fs
    .readdirSync(QUIZZES_DIR)
    .filter((f) => f.endsWith(".js"))
    .sort();
  const byStoryId = new Map();
  for (const file of files) {
      const mod = await import(pathToFileURL(path.join(QUIZZES_DIR, file)).href);
    const { storyId, questions } = mod.default;
    if (!storyId) {
      throw new Error(`Quiz module ${file} has no storyId`);
    }
    if (byStoryId.has(storyId)) {
      throw new Error(`Duplicate quiz module for story "${storyId}" (${file})`);
    }
    byStoryId.set(storyId, questions);
  }
  return byStoryId;
}

// Recreate the database from scratch so seeding is idempotent — but carry
// accounts, sessions, reading progress, and any manually-set "reviewed"
// status over, so re-seeding content doesn't sign everyone out, erase a
// user's place, or lose review work.
let saved = {
  users: [],
  sessions: [],
  progress: [],
  lastRead: [],
  days: [],
  quizAttempts: [],
  reviewed: new Set(),
};
if (fs.existsSync(DB_PATH)) {
  try {
    const old = openDb();
    saved.users = old.prepare("SELECT * FROM users").all();
    saved.sessions = old.prepare("SELECT * FROM sessions").all();
    saved.progress = old.prepare("SELECT * FROM reading_progress").all();
    saved.lastRead = old.prepare("SELECT * FROM last_read").all();
    saved.days = old.prepare("SELECT * FROM reading_days").all();
    saved.quizAttempts = old.prepare("SELECT * FROM quiz_attempts").all();
    saved.reviewed = new Set(
      old
        .prepare("SELECT id FROM stories WHERE content_status = 'reviewed'")
        .all()
        .map((r) => r.id),
    );
    old.close();
  } catch {
    // Old DB predates some tables/columns; whatever was read survives, the rest resets.
  }
  fs.unlinkSync(DB_PATH);
}

const contentById = await loadContentModules();
const quizzesByStoryId = await loadQuizModules();

const db = openDb();
db.exec(SCHEMA);

const insertStory = db.prepare(
  `INSERT INTO stories (id, title, epic, section, section_sequence, source_attribution, sequence, description, content_status, review_flag)
   VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
);
const insertChapter = db.prepare(
  `INSERT INTO chapters (id, story_id, title, sequence, recap, body, significance)
   VALUES (?, ?, ?, ?, ?, ?, ?)`,
);
const insertCharacter = db.prepare(
  `INSERT INTO characters (id, name, aliases, role, dharma, bio, relations)
   VALUES (?, ?, ?, ?, ?, ?, ?)`,
);
const insertStoryCharacter = db.prepare(
  "INSERT OR IGNORE INTO story_characters (story_id, character_id) VALUES (?, ?)",
);
const insertQuizQuestion = db.prepare(
  `INSERT INTO quiz_questions (id, story_id, sequence, prompt, choices, correct_index, explanation)
   VALUES (?, ?, ?, ?, ?, ?, ?)`,
);

const characterIds = new Set();
for (const c of characters) {
  characterIds.add(c.id);
  insertCharacter.run(
    c.id,
    c.name,
    JSON.stringify(c.aliases ?? []),
    c.role,
    c.dharma,
    c.bio,
    JSON.stringify(c.relations ?? []),
  );
}

let chapterCount = 0;
let generatedCount = 0;
let plannedCount = 0;
let quizQuestionCount = 0;
let quizzedStoryCount = 0;
const catalogIds = new Set();

for (const story of catalog) {
  if (catalogIds.has(story.id)) {
    throw new Error(`Duplicate catalog story id "${story.id}"`);
  }
  catalogIds.add(story.id);

  const chapters = contentById.get(story.id) ?? [];
  const status = saved.reviewed.has(story.id)
    ? "reviewed"
    : chapters.length > 0
      ? "generated"
      : "planned";
  if (status === "planned") plannedCount++;
  else generatedCount++;

  insertStory.run(
    story.id,
    story.title,
    story.epic,
    story.section ?? "",
    story.sectionSequence ?? 0,
    story.sourceAttribution,
    story.sequence,
    story.description,
    status,
    story.reviewFlag ?? null,
  );

  for (const characterId of story.characterIds ?? []) {
    if (!characterIds.has(characterId)) {
      console.warn(`  ! ${story.id}: unknown characterId "${characterId}" (skipped)`);
      continue;
    }
    insertStoryCharacter.run(story.id, characterId);
  }

  chapters.forEach((ch, i) => {
    insertChapter.run(
      `${story.id}--${i + 1}`,
      story.id,
      ch.title,
      i + 1,
      ch.recap ?? null,
      ch.body.trim(),
      ch.significance.trim(),
    );
    chapterCount++;
  });

  const questions = quizzesByStoryId.get(story.id) ?? [];
  questions.forEach((q, i) => {
    insertQuizQuestion.run(
      `${story.id}--quiz${i + 1}`,
      story.id,
      i + 1,
      q.prompt,
      JSON.stringify(q.choices),
      q.correctIndex,
      q.explanation,
    );
    quizQuestionCount++;
  });
  if (questions.length > 0) quizzedStoryCount++;
}

// Content modules with no matching catalog entry would silently vanish from
// the app, so fail loudly instead.
for (const id of contentById.keys()) {
  if (!catalogIds.has(id)) {
    throw new Error(
      `Content module "${id}" has no matching catalog entry — add it to server/content/catalog/.`,
    );
  }
}

// Same fail-loudly guarantee for quizzes: a quiz keyed to an id that isn't
// in the catalog would silently never appear.
for (const id of quizzesByStoryId.keys()) {
  if (!catalogIds.has(id)) {
    throw new Error(
      `Quiz module for "${id}" has no matching catalog entry — add it to server/content/catalog/.`,
    );
  }
}

// Restore accounts and sessions untouched — they don't reference content,
// so nothing here can be stale the way progress rows can.
for (const row of saved.users) {
  db.prepare(
    `INSERT INTO users (id, email, password_hash, password_salt, display_name, avatar, theme, text_size, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
  ).run(
    row.id,
    row.email,
    row.password_hash,
    row.password_salt,
    row.display_name,
    row.avatar,
    row.theme ?? "light",
    row.text_size ?? "medium",
    row.created_at,
  );
}
for (const row of saved.sessions) {
  db.prepare(
    "INSERT INTO sessions (token, user_id, created_at, expires_at) VALUES (?, ?, ?, ?)",
  ).run(row.token, row.user_id, row.created_at, row.expires_at);
}

// Restore progress rows whose chapters/stories still exist.
const chapterExists = db.prepare("SELECT 1 FROM chapters WHERE id = ?");
for (const row of saved.progress) {
  if (!chapterExists.get(row.chapter_id)) continue;
  db.prepare(
    "INSERT INTO reading_progress (user_id, chapter_id, opened_at, completed_at) VALUES (?, ?, ?, ?)",
  ).run(row.user_id, row.chapter_id, row.opened_at, row.completed_at);
}
for (const row of saved.lastRead) {
  if (!chapterExists.get(row.chapter_id)) continue;
  db.prepare(
    "INSERT INTO last_read (user_id, story_id, chapter_id, updated_at) VALUES (?, ?, ?, ?)",
  ).run(row.user_id, row.story_id, row.chapter_id, row.updated_at);
}
for (const row of saved.days) {
  db.prepare("INSERT INTO reading_days (user_id, day) VALUES (?, ?)").run(
    row.user_id,
    row.day,
  );
}

// Restore quiz attempts whose story still exists — a story could in theory
// be removed from the catalog entirely, the same edge case handled for
// progress rows above.
const storyExists = db.prepare("SELECT 1 FROM stories WHERE id = ?");
for (const row of saved.quizAttempts) {
  if (!storyExists.get(row.story_id)) continue;
  db.prepare(
    `INSERT INTO quiz_attempts (id, user_id, story_id, score, total, completed_at)
     VALUES (?, ?, ?, ?, ?, ?)`,
  ).run(row.id, row.user_id, row.story_id, row.score, row.total, row.completed_at);
}

console.log(
  `Seeded ${catalog.length} stories (${generatedCount} with content, ${plannedCount} planned), ` +
    `${chapterCount} chapters, ${characters.length} characters, ` +
    `${quizQuestionCount} quiz questions across ${quizzedStoryCount} stories -> ${DB_PATH}`,
);
if (saved.users.length > 0) {
  console.log(`Carried over ${saved.users.length} account(s) and ${saved.sessions.length} session(s).`);
}
if (saved.quizAttempts.length > 0) {
  console.log(`Carried over ${saved.quizAttempts.length} quiz attempt(s).`);
}
