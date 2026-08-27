# enlightend

A mobile-first reading app for Hindu sacred stories (itihasa and Puranic narrative), presented as chapter-based, ebook-style reading experiences. Ships as both a React web app and a native SwiftUI iOS app, sharing one Express/SQLite backend.

The catalog spans 503 stories across 6 collections — Ramayana, Mahabharata, Krishna & the Bhagavata Purana, Shiva & the Shiva Purana, Devi & the Devi Mahatmyam, and Sages & Devotees — designed to grow toward a much larger library over time. 312 stories (659 chapters) currently have full prose content, each with a matching 5-question comprehension quiz; the rest are catalogued and shown as "Coming soon." 74 character bios are cross-linked across stories, with typed relationships (parent, guru, rival, avatar-of, ...) to each other.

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
  characters.js       # all 74 character entries, each with typed relations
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
- `GET /api/reflections` — all saved reflections for the user, ordered by `updated_at DESC`, enriched with chapter/story/epic metadata
- `GET /api/reflections/:chapterId` — user's reflection for a specific chapter
- `PUT /api/reflections/:chapterId` — `{ prompt, body }`; creates or updates a personal reflection
- `DELETE /api/reflections/:chapterId` — deletes the reflection for a specific chapter
- `GET /api/sadhana` / `GET /api/sadhana/:id` — curated 7-day thematic sadhana reading paths, enriched with the user's day-by-day completion status and active day recommendations
- `POST /api/progress/opened` / `POST /api/progress/completed` — `{ chapterId }`
- `POST /api/chat` — `{ messages: [{role, content}, ...] }`; a keyword-grounded Q&A assistant scoped to the app's own catalog and written chapters (see `server/chat.js`). Requires `ANTHROPIC_API_KEY`; returns 503 with a clear message if it isn't set, 429 if the per-reader hourly rate limit is hit.

## Product notes

- Every written chapter has a **significance** section (dharmic/spiritual meaning), visually distinct from the narrative — never optional.
- Chapters after the first show a one-line **recap**.
- Character names in chapter text are tappable, linking to character pages. Character pages show typed relationships to other characters (parent, guru, rival, avatar-of, ...), grouped by kind, plus every story a character appears in across the whole catalog — including stories not yet written. Both web and iOS feature an interactive radial **Constellation Map** (`LineageConstellation.tsx` / `LineageConstellationView.swift`) and structured **Genealogy** mode with category filters (Family, Devotion, Allies, Rivals, Divine).
- **Sacred Dharmic Glossary & In-Reader Concept Glosses**: dense philosophical terms, celestial astras, and sacred rituals (*dharma*, *svadharma*, *tapasya*, *brahmastra*, *pashupatastra*, *samadhi*, *chakravyuha*, *yajna*, etc.) are annotated directly in chapter prose on both web and iOS. Tapping any annotated term reveals an illuminated definition card with Sanskrit typography, authentic phonetic guide, audio pronunciation playback, and theological context without disrupting reading flow.
- **Sacred Shlokas & Chants Showcase**: pivotal scriptural turning points feature illuminated sacred verse cards with original Devanagari script, IAST transliteration, English translation, expandable word-by-word sandhi breakdown (*pada-chedha*), and tap-to-listen Vedic chanting audio accompanied by acoustic tanpura harmonics.
- **Dharmic Contemplation Card Share & Image Generator**: readers can generate high-resolution, square visual quote cards (Temple Parchment and Sanctuary Night aesthetics) from any shloka or teaching for downloading as PNG or sharing via native OS share sheets and clipboard.
- **Scriptural Concordance & Cross-Epic Lineages**: interactive concordance threads tracing celestial astras (*Pashupatastra*), divine boons and curses (Amba's vow, the Eight Vasus, Parashurama's curse), and dynasty lineages (*Sūryavaṁśa* and *Candravaṁśa*) through Origin, Interlude, and Fulfillment stages across different epics.
- **Thematic Sadhana & Guided Reading Paths**: curated 7-day contemplative reading journeys (*Dharma in Moral Dilemma*, *The Path of Pure Devotion*, *Shakti: The Divine Feminine*, *Mastering Mind, Ego & Illusion*) connecting sacred stories across epics into cohesive daily contemplations, featuring 7-petal sacred Mandala visual progress tracking.
- **Dharmic Reflections & Spiritual Journal**: users can record personal spiritual reflections, contemplations, and prayers directly under each chapter's significance section. Features guided contemplative prompts ("Focus 1, 2, 3"), debounced auto-saving, and a dedicated cross-platform Spiritual Journal (`/journal` on web, `JournalView` on iOS) with collection filters, chapter deep-links, and full Markdown export digest.
- **Search & Discovery Command Palette**: instant global search (`⌘K` on web, search button in native iOS Library) across 503 stories, characters, and dharmic concepts with thematic facets (*Divine Avatars*, *Tapasya & Boons*, *Dharma & War*).
- **Offline Reader Persistence & Chapter Pre-caching**: chapters and upcoming next chapters are automatically cached for offline contemplation; progress tracking is queued locally and seamlessly synchronized upon reconnection.
- "Continue Reading" resumes at the story's last-read chapter.
- Home features a lunisolar Hindu festival calendar banner with verified tithi windows (Maha Shivaratri, Ram Navami, Guru Purnima, Krishna Janmashtami, Ganesh Chaturthi, Navratri, Diwali) deep-linking directly to corresponding sacred narratives.
- **Web Sacred Audio Companion**: in-browser Web Audio API synthesis generating a classical acoustic Tanpura drone (`Sa-Pa` harmonic bridge warmth) alongside respectful Indian English (`en-IN`) speech narration, paragraph tracking, and unhurried cadence controls (`0.85x`, `1.0x`, `1.15x`).
- Home and My Journey both group stories by collection (and, in My Journey, by section/kanda); stories with no content yet are visually muted and marked "Coming soon" rather than hidden, so the full scope of the catalog is always visible.
- Every written story has a matching 5-question comprehension quiz, kept 1:1 with written content. Quizzes feature balanced option placement, dynamic shuffle per attempt, and post-answer **Dharmic Insight** cards that deepen reflection on scriptural nuances rather than standard pass/fail testing.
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
- **Interactive Dharmic Constellation & Lineage Map**:
  - Interactive radial constellation visualizer in Character Detail (`LineageConstellationView.swift`) with central diya flame core, orbital relation nodes connected by delicate hairline vectors, category filters (Family, Devotion, Allies, Rivals, Divine), haptic sensory cues, and instant navigation.
  - Interactive segment switcher toggling between Constellation map and structured Genealogy list modes.
- **Sacred Audio Companion & Meditative Tanpura Ambience**:
  - Integrated speech narration with respectful English (India) pronunciation, synchronized paragraph tracking, and unhurried cadence controls (`0.85x`, `1.0x`, `1.15x`).
  - Mathematical acoustic synthesis of a 4-string classical Indian tanpura drone (`AVAudioEngine`), generating rich harmonic resonance in-memory without external asset weight.
  - Lock-screen Now Playing integration with Control Center remote commands and background audio capabilities.
  - Floating illuminated mini-player bar and companion drawer (`AudioCompanionSheet`).
- Interactive character lore sheets in the chapter reader: tapping any highlighted sacred figure or alias opens an illuminated genealogy sheet detailing their lineage, typed bonds, and cross-epic appearances without losing your reading position.
- **Interactive Dharmic Gloss Sheets**: tapping highlighted Sanskrit terms or philosophical concepts opens a native sheet (`DharmicGlossSheet.swift`) presenting Sanskrit script, concise definitions, and spiritual significance.
- **Sacred Dharmic Reflections & Spiritual Journal**: native contemplation drawer in chapter reader (`ChapterReflectionSheet.swift`) with haptic feedback, dedicated `JournalView` with collection filters, and native share sheet digest export.
- **Sacred Shloka Cards with Tanpura Chanting**: illuminated verse cards in `ChapterReaderView` (`SacredShlokaCardView.swift`) with Devanagari typography, expandable Pada-Chedha breakdown, and `AVSpeechSynthesizer` chanting with `TanpuraSynthesizer` harmonic resonance.
- **Dharmic Contemplation Card Share Sheet**: native `ImageRenderer` card synthesis (`ShareContemplationSheet.swift`) generating high-resolution shareable imagery directly from shlokas and reflections with native `UIActivityViewController` integration.
- **Scriptural Concordance Views**: native timeline views (`ConcordanceThreadView.swift`) in `StoryDetailView` and `CharacterDetailView` illuminating cross-epic prophecy, boon, and lineage connections.
- **Thematic Sadhana Hub & Detail Views**: native `SadhanaListView` and `SadhanaDetailView` with circular 7-petal Mandala progress indicators, daily contemplation callouts, and tactile haptics.
- Reader typography scaling and haptic sensory feedback across chapter completion, text sizing, and quiz verification.
- **Home-screen widgets** (`EnlightendWidgetExtension` target): Continue Reading, Quote of the Day, and Engagement Flame widget with full deep-linking (`enlightend://chapter/<id>`, `enlightend://story/<id>`, `enlightend://journey`).
- Dynamic backend targeting via `API_BASE_URL` environment variable or Info.plist configuration for physical device deployments.
- **Dynamic Reading Themes**: settings-level dark and light theme switching that updates the Library, Reader, Constellation, and Quiz screens in real-time.
- A local, on-device daily reading-reminder notification (Profile → Notifications) — no backend involved.
- Account details (avatar picker, display name, change password) and About screens under Profile.

Not yet built natively: Apple/Phone sign-in (shown as "coming soon" — needs real provider entitlements this environment doesn't have configured).
