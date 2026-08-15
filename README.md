# enlightend

A mobile-first reading app for Hindu sacred stories (itihasa and Puranic narrative), presented as chapter-based, ebook-style reading experiences. Ships as both a React web app and a native SwiftUI iOS app, sharing one Express/SQLite backend.

The catalog spans 503 stories across 6 collections — Ramayana, Mahabharata, Krishna & the Bhagavata Purana, Shiva & the Shiva Purana, Devi & the Devi Mahatmyam, and Sages & Devotees — designed to grow toward a much larger library over time. 312 stories (659 chapters) currently have full prose content, each with a matching 5-question comprehension quiz; the rest are catalogued and shown as "Coming soon." 66 character bios are cross-linked across stories, with typed relationships (parent, guru, rival, avatar-of, ...) to each other.

> **Content status:** everything in `server/content/` is a first draft awaiting human review. See [CONTENT_NOTES.md](CONTENT_NOTES.md) for the full list of flagged uncertainties, sourcing notes, and editorial choices — including a priority fact-check list.

## Stack

- **Web frontend:** React 19 + TypeScript + Vite, `react-router-dom`
- **iOS app:** Native Swift/SwiftUI, iOS 17+, XcodeGen-generated project (`ios/project.yml`) — see [Native iOS app](#native-ios-app) below
- **Backend:** Node/Express REST API, shared by both clients, cookie-based session auth
- **Database:** SQLite via Node's built-in `node:sqlite` (no native deps). Plain-SQL schema in `server/db.js`, designed to port to Postgres with minimal edits.

## Running it

```bash
npm install
npm run seed   # create + populate server/enlightend.sqlite
npm run dev    # starts API (:3001) and Vite (:5173) together
```

Then open http://localhost:5173. The Vite dev server proxies `/api` to the Express server.

Other scripts: `npm run server` (API only), `npm run build`, `npm run preview` (serves the production build, still proxying to :3001), `npm run lint`, `npm run review -- <story-id>` (mark a story's content as human-reviewed — see below).

**Optional: the in-app chat assistant.** Copy `.env.example` to `.env` and add an `ANTHROPIC_API_KEY` (from [console.anthropic.com](https://console.anthropic.com/)) to enable it. The rest of the app works fully without it — the chat widget just shows a friendly "not configured" message until a key is set.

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
  characters.js       # all 66 character entries, each with typed relations
                      #   ({ id, as, kind }) to other characters
```

`npm run seed` merges the two: every catalog entry becomes a row in `stories`, with chapters from the matching content module if one exists. A story's `content_status` is computed automatically — `"planned"` (no content module), `"generated"` (module exists), or `"reviewed"` (set by a human, see below) — and, along with reading progress, survives re-seeding.

**To write the next batch of stories:** add a `.js` file to `server/content/stories/` exporting `{ id, chapters }` for a catalog id that doesn't have content yet, then `npm run seed`. No schema, API, or frontend changes are needed — the whole pipeline is data-driven.

**To mark a story as fact-checked:** `npm run review -- <story-id>` flips it to `content_status: "reviewed"` directly in the database. This is intentionally a script, not an admin UI — there isn't one yet.

## Structure

```
server/
  db.js            # DB open + schema (users, sessions, stories, chapters,
                   #   characters, story_characters, quiz_questions,
                   #   quiz_attempts, reading_progress, last_read,
                   #   reading_days)
  seed.js          # merges catalog/ + stories/ into the DB (idempotent;
                   #   carries over accounts, sessions, and progress
                   #   across reseeds)
  mark-reviewed.js # npm run review -- <id>
  index.js         # Express REST API
  chat.js          # chat assistant: catalog index, keyword grounding,
                   #   system prompt, Anthropic API call
  content/         # see "Content pipeline" above
src/
  api.ts           # typed REST client
  auth.tsx         # session/account context (signup, login, logout,
                   #   profile updates)
  components/
    LinkedText.tsx     # auto-links character names in narrative text
    ChatWidget.tsx     # floating "Ask enlightend" assistant
    PublicHeader.tsx   # signed-out pill header (Login/Signup)
    BrandMark.tsx      # the diya (lamp) logo mark, used in every header
  pages/           # Landing, Login, Signup, Home, StoryDetail,
                   #   ChapterReader, CharacterPage, Journey, Quizzes,
                   #   Profile
ios/               # native SwiftUI app — see "Native iOS app" below
```

## API

Auth (cookie session, `enlightend_session`):
- `POST /api/auth/signup` / `POST /api/auth/login` / `POST /api/auth/logout`
- `GET /api/auth/me` — current session's user
- `PATCH /api/auth/me` — update `displayName`, `avatar`, or `theme`
- `POST /api/auth/change-password`

Content (all require a session):
- `GET /api/stories` — all stories (in fixed epic → section → sequence order) with per-story reading progress, `contentStatus`, and `reviewFlag`
- `GET /api/stories/:id` — story + chapter TOC (empty if not yet written) + characters + progress
- `GET /api/chapters/:id` — chapter body, significance, recap, prev/next, story characters
- `GET /api/characters` / `GET /api/characters/:id` — character bios, typed `relations` to other characters, every story the character appears in (including unwritten ones), enriched `relatedCharacters`
- `GET /api/journey` — hierarchical progress (epic → section → story, with `planned`/`unread`/`in_progress`/`completed` state) plus summary stats for the My Journey page
- `GET /api/quizzes` / `GET /api/quizzes/:storyId` — quiz list and a single story's 5 questions
- `POST /api/quizzes/:storyId/attempt` — `{ answers }`; score is always recomputed server-side, never trusted from the client
- `POST /api/progress/opened` / `POST /api/progress/completed` — `{ chapterId }`
- `POST /api/chat` — `{ messages: [{role, content}, ...] }`; a keyword-grounded Q&A assistant scoped to the app's own catalog and written chapters (see `server/chat.js`). Requires `ANTHROPIC_API_KEY`; returns 503 with a clear message if it isn't set, 429 if the per-reader hourly rate limit is hit.

## Product notes

- Every written chapter has a **significance** section (dharmic/spiritual meaning), visually distinct from the narrative — never optional.
- Chapters after the first show a one-line **recap**.
- Character names in chapter text are tappable, linking to character pages. Character pages show typed relationships to other characters (parent, guru, rival, avatar-of, ...), grouped by kind, plus every story a character appears in across the whole catalog — including stories not yet written.
- "Continue Reading" resumes at the story's last-read chapter.
- Home and My Journey both group stories by collection (and, in My Journey, by section/kanda); stories with no content yet are visually muted and marked "Coming soon" rather than hidden, so the full scope of the catalog is always visible.
- Every written story has a matching 5-question comprehension quiz, kept 1:1 with written content.
- A floating chat assistant (bottom-right, on every authenticated page) answers questions about the stories and characters, grounded in the app's own catalog and written chapters rather than general knowledge alone. No conversation history is saved server-side.

## Native iOS app

`ios/` is a native Swift/SwiftUI app (iOS 17+), built with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from `ios/project.yml` — the generated `Enlightend.xcodeproj` itself is gitignored (`project.yml` is the source of truth), so run `xcodegen generate` after pulling before opening it in Xcode. It talks to the same Express API as the web app over HTTP with cookie-based session auth.

```bash
cd ios
xcodegen generate
open Enlightend.xcodeproj   # build/run the "Enlightend" scheme on a simulator
```

The app runs against `http://localhost:3001` (the same dev backend as web) — start it with `npm run server` from the repo root first.

Two design systems, deliberately: onboarding/auth screens use a light Charter-based theme matching the web app; the Library/reading screens use a separate dark warm palette (`LibraryPalette.swift`, Fraunces + Inter) built specifically for the native reading experience.

Native-only features beyond what's described above for web:
- Conversational onboarding (typed greeting, returning-user check, email signup with post-signup personalization).
- A **Continue Reading home-screen widget** (`EnlightendWidgetExtension` target, small + medium sizes) — reads a snapshot the app writes to a shared App Group whenever "continue reading" changes, and deep-links back into the exact chapter via a custom `enlightend://` URL scheme.
- A local, on-device daily reading-reminder notification (Profile → Notifications) — no backend involved.
- Account details (avatar picker, display name, change password) and About screens under Profile.

Not yet built natively: Apple/Phone sign-in (shown as "coming soon" — needs real provider entitlements this environment doesn't have configured), a settings-level dark-mode toggle for the Library screens (the field exists on the account and syncs from web, but native Library screens don't yet branch on it).
