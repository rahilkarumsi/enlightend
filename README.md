# enlightend

A mobile-first reading app for Hindu sacred stories (itihasa and Puranic narrative), presented as chapter-based, ebook-style reading experiences.

The catalog spans 503 stories across 6 collections — Ramayana, Mahabharata, Krishna & the Bhagavata Purana, Shiva & the Shiva Purana, Devi & the Devi Mahatmyam, and Sages & Devotees — designed to grow toward a much larger library over time. 62 stories (147 chapters) currently have full prose content; the rest are catalogued and shown as "Coming soon."

> **Content status:** everything in `server/content/` is a first draft awaiting human review. See [CONTENT_NOTES.md](CONTENT_NOTES.md) for the full list of flagged uncertainties, sourcing notes, and editorial choices — including a priority fact-check list.

## Stack

- **Frontend:** React 19 + TypeScript + Vite, `react-router-dom`
- **Backend:** Node/Express REST API
- **Database:** SQLite via Node's built-in `node:sqlite` (no native deps). Plain-SQL schema in `server/db.js`, designed to port to Postgres with minimal edits.

## Running it

```bash
npm install
npm run seed   # create + populate server/enlightend.sqlite
npm run dev    # starts API (:3001) and Vite (:5173) together
```

Then open http://localhost:5173. The Vite dev server proxies `/api` to the Express server.

Other scripts: `npm run server` (API only), `npm run build`, `npm run preview` (serves the production build, still proxying to :3001), `npm run lint`, `npm run review -- <story-id>` (mark a story's content as human-reviewed — see below).

## Content pipeline

The catalog and the prose are deliberately separate, so the full story list can exist — and be browsable, and show up in My Journey — well ahead of the writing:

```
server/content/
  catalog/           # the AUTHORITATIVE list of all 503 stories: title, epic,
                      #   section (kanda/parva/arc), order, description,
                      #   source attribution, review flag, character links.
                      #   One file per collection + index.js that merges them.
  stories/           # PROSE for stories that have been written so far.
                      #   Each file exports { id, chapters }; id must match
                      #   a catalog entry. No matching file = zero chapters,
                      #   shown in the app as "Coming soon."
  characters.js       # all 65 character entries
```

`npm run seed` merges the two: every catalog entry becomes a row in `stories`, with chapters from the matching content module if one exists. A story's `content_status` is computed automatically — `"planned"` (no content module), `"generated"` (module exists), or `"reviewed"` (set by a human, see below) — and, along with reading progress, survives re-seeding.

**To write the next batch of stories:** add a `.js` file to `server/content/stories/` exporting `{ id, chapters }` for a catalog id that doesn't have content yet, then `npm run seed`. No schema, API, or frontend changes are needed — the whole pipeline is data-driven.

**To mark a story as fact-checked:** `npm run review -- <story-id>` flips it to `content_status: "reviewed"` directly in the database. This is intentionally a script, not an admin UI — there isn't one yet.

## Structure

```
server/
  db.js            # DB open + schema (stories, chapters, characters,
                   #   story_characters, reading_progress, last_read,
                   #   reading_days)
  seed.js          # merges catalog/ + stories/ into the DB (idempotent)
  mark-reviewed.js # npm run review -- <id>
  index.js         # Express REST API
  content/         # see "Content pipeline" above
src/
  api.ts           # typed REST client
  components/LinkedText.tsx   # auto-links character names in narrative text
  pages/           # Home, StoryDetail, ChapterReader, CharacterPage, Journey
```

## API

- `GET /api/stories` — all stories (in fixed epic → section → sequence order) with per-story reading progress, `contentStatus`, and `reviewFlag`
- `GET /api/stories/:id` — story + chapter TOC (empty if not yet written) + characters + progress
- `GET /api/chapters/:id` — chapter body, significance, recap, prev/next, story characters
- `GET /api/characters` / `GET /api/characters/:id` — character bios, linked stories, related characters
- `GET /api/journey` — hierarchical progress (epic → section → story, with `planned`/`unread`/`in_progress`/`completed` state) plus summary stats for the My Journey page
- `POST /api/progress/opened` / `POST /api/progress/completed` — `{ chapterId }`; progress is tracked for a single `guest` user for now

## Product notes

- Every written chapter has a **significance** section (dharmic/spiritual meaning), visually distinct from the narrative — never optional.
- Chapters after the first show a one-line **recap**.
- Character names in chapter text are tappable, linking to character pages.
- "Continue Reading" resumes at the story's last-read chapter.
- Home and My Journey both group stories by collection (and, in My Journey, by section/kanda); stories with no content yet are visually muted and marked "Coming soon" rather than hidden, so the full scope of the catalog is always visible.
