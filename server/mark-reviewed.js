// Usage: node server/mark-reviewed.js <story-id> [<story-id> ...]
// Flips a story's content_status to "reviewed" directly in the live DB.
// This status survives future `npm run seed` runs (see seed.js), so use
// this once you've fact-checked a story's content against real sources.
import { openDb } from "./db.js";

const ids = process.argv.slice(2);
if (ids.length === 0) {
  console.error("Usage: node server/mark-reviewed.js <story-id> [<story-id> ...]");
  console.error("       node server/mark-reviewed.js --list     (show what's reviewable)");
  process.exit(1);
}

const db = openDb();

if (ids[0] === "--list") {
  const rows = db
    .prepare(
      "SELECT id, title, content_status FROM stories WHERE content_status != 'planned' ORDER BY epic, section_sequence, sequence",
    )
    .all();
  for (const r of rows) console.log(`${r.content_status.padEnd(10)} ${r.id}  (${r.title})`);
  process.exit(0);
}

const update = db.prepare(
  "UPDATE stories SET content_status = 'reviewed' WHERE id = ?",
);
for (const id of ids) {
  const story = db.prepare("SELECT id, content_status FROM stories WHERE id = ?").get(id);
  if (!story) {
    console.warn(`! no story with id "${id}" — skipped`);
    continue;
  }
  if (story.content_status === "planned") {
    console.warn(`! "${id}" has no content yet (still planned) — skipped`);
    continue;
  }
  update.run(id);
  console.log(`✓ ${id} marked reviewed`);
}
