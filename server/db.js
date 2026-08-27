import { DatabaseSync } from "node:sqlite";
import { fileURLToPath } from "node:url";
import path from "node:path";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
export const DB_PATH = path.join(__dirname, "enlightend.sqlite");

export function openDb() {
  const db = new DatabaseSync(DB_PATH);
  db.exec("PRAGMA foreign_keys = ON;");
  return db;
}

// Schema is deliberately plain SQL with generic types so it ports to
// Postgres with minimal edits (INTEGER PRIMARY KEY -> SERIAL, etc.).
export const SCHEMA = `
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  password_salt TEXT NOT NULL,
  display_name TEXT NOT NULL,
  avatar TEXT NOT NULL DEFAULT '🪔',
  theme TEXT NOT NULL DEFAULT 'light',
  text_size TEXT NOT NULL DEFAULT 'medium',
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS sessions (
  token TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at TEXT NOT NULL,
  expires_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS stories (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  epic TEXT NOT NULL,
  section TEXT NOT NULL DEFAULT '',
  section_sequence INTEGER NOT NULL DEFAULT 0,
  source_attribution TEXT NOT NULL,
  sequence INTEGER NOT NULL,
  description TEXT NOT NULL,
  content_status TEXT NOT NULL DEFAULT 'planned',
  review_flag TEXT
);

CREATE TABLE IF NOT EXISTS chapters (
  id TEXT PRIMARY KEY,
  story_id TEXT NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  sequence INTEGER NOT NULL,
  recap TEXT,
  body TEXT NOT NULL,
  significance TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS characters (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  aliases TEXT NOT NULL DEFAULT '[]',
  role TEXT NOT NULL,
  dharma TEXT NOT NULL,
  bio TEXT NOT NULL,
  relations TEXT NOT NULL DEFAULT '[]'
);

CREATE TABLE IF NOT EXISTS story_characters (
  story_id TEXT NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
  character_id TEXT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  PRIMARY KEY (story_id, character_id)
);

CREATE TABLE IF NOT EXISTS reading_progress (
  user_id TEXT NOT NULL DEFAULT 'guest',
  chapter_id TEXT NOT NULL REFERENCES chapters(id) ON DELETE CASCADE,
  opened_at TEXT,
  completed_at TEXT,
  PRIMARY KEY (user_id, chapter_id)
);

CREATE TABLE IF NOT EXISTS last_read (
  user_id TEXT NOT NULL DEFAULT 'guest',
  story_id TEXT NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
  chapter_id TEXT NOT NULL REFERENCES chapters(id) ON DELETE CASCADE,
  updated_at TEXT NOT NULL,
  PRIMARY KEY (user_id, story_id)
);

CREATE TABLE IF NOT EXISTS reading_days (
  user_id TEXT NOT NULL DEFAULT 'guest',
  day TEXT NOT NULL,
  PRIMARY KEY (user_id, day)
);

CREATE TABLE IF NOT EXISTS quiz_questions (
  id TEXT PRIMARY KEY,
  story_id TEXT NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
  sequence INTEGER NOT NULL,
  prompt TEXT NOT NULL,
  choices TEXT NOT NULL,
  correct_index INTEGER NOT NULL,
  explanation TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS quiz_attempts (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  story_id TEXT NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
  score INTEGER NOT NULL,
  total INTEGER NOT NULL,
  completed_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS reflections (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  chapter_id TEXT NOT NULL REFERENCES chapters(id) ON DELETE CASCADE,
  story_id TEXT NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
  prompt TEXT NOT NULL,
  body TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, chapter_id)
);

CREATE INDEX IF NOT EXISTS idx_chapters_story ON chapters(story_id, sequence);
CREATE INDEX IF NOT EXISTS idx_story_characters_char ON story_characters(character_id);
CREATE INDEX IF NOT EXISTS idx_reflections_user ON reflections(user_id, updated_at);
CREATE INDEX IF NOT EXISTS idx_quiz_questions_story ON quiz_questions(story_id, sequence);
CREATE INDEX IF NOT EXISTS idx_quiz_attempts_user_story ON quiz_attempts(user_id, story_id);
`;
