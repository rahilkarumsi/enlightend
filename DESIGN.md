---
name: enlightend
description: A mobile-first, ebook-style reading app for Hindu sacred stories
colors:
  paper: "#faf6ee"
  paper-raised: "#ffffff"
  ink: "#2b2118"
  ink-soft: "#6b5d4f"
  ink-faint: "#9c8d7c"
  maroon: "#7a2e2e"
  maroon-dark: "#5f2323"
  saffron: "#b8741a"
  saffron-text: "#8d5914"
  saffron-wash: "#f7ecd9"
  hairline: "#e4dccc"
  kajal: "#17110b"
  paper-raised-dark: "#2a1e12"
  saffron-wash-dark: "#3d2810"
typography:
  display:
    fontFamily: "Charter, 'Iowan Old Style', Georgia, 'Times New Roman', serif"
    fontSize: "2rem"
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: "-0.015em"
  headline:
    fontFamily: "Charter, 'Iowan Old Style', Georgia, 'Times New Roman', serif"
    fontSize: "1.7rem"
    fontWeight: 400
    letterSpacing: "-0.01em"
    lineHeight: 1.25
  title:
    fontFamily: "Charter, 'Iowan Old Style', Georgia, 'Times New Roman', serif"
    fontSize: "1.25rem"
    fontWeight: 600
    lineHeight: 1.3
  body:
    fontFamily: "Charter, 'Iowan Old Style', Georgia, 'Times New Roman', serif"
    fontSize: "1.06rem"
    fontWeight: 400
    lineHeight: 1.75
  label:
    fontFamily: "Charter, 'Iowan Old Style', Georgia, 'Times New Roman', serif"
    fontSize: "0.78rem"
    fontWeight: 400
    lineHeight: 1.4
    letterSpacing: "0.13em"
rounded:
  sm: "8px"
  md: "10px"
  pill: "999px"
spacing:
  xs: "0.5rem"
  sm: "0.9rem"
  md: "1.25rem"
  lg: "2rem"
  xl: "2.5rem"
components:
  button-primary:
    backgroundColor: "{colors.maroon}"
    textColor: "#ffffff"
    rounded: "{rounded.sm}"
    padding: "0.7rem 1.3rem"
  button-primary-hover:
    backgroundColor: "{colors.maroon-dark}"
  button-secondary:
    backgroundColor: "{colors.paper-raised}"
    textColor: "{colors.maroon}"
    rounded: "{rounded.sm}"
    padding: "0.7rem 1rem"
  chip:
    backgroundColor: "{colors.paper-raised}"
    textColor: "{colors.maroon}"
    rounded: "{rounded.pill}"
    padding: "0.35rem 0.85rem"
  story-card:
    backgroundColor: "{colors.paper-raised}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    padding: "1rem 1.1rem"
  auth-card:
    backgroundColor: "{colors.paper-raised}"
    textColor: "{colors.ink}"
    rounded: "12px"
    padding: "2.25rem 2rem"
  field-input:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    rounded: "{rounded.sm}"
    padding: "0.65rem 0.8rem"
---

# Design System: enlightend

## 1. Overview

**Creative North Star: "The Temple Threshold"**

enlightend is the moment of stepping from ordinary life into sacred space — not through ceremony or gatekeeping, but through an open, unhurried doorway. The visual system is built around a warm paper ground, ink-dark text, and two accents drawn straight from ritual life: maroon like dried ink or oxblood, saffron like marigold offerings. Nothing about the interface postures as an institution; it reads instead like a well-bound book someone has trusted you with.

The system is deliberately quiet. There are no shadows anywhere in the app — depth comes from tone shifts (paper → paper-raised → saffron-wash) and hairline borders, never elevation tricks. Typography carries almost the entire weight of the hierarchy: one serif family, Charter, used at every size from the 2rem home title down to 0.72rem collection labels, so the app never feels like it's borrowing a second voice.

This explicitly rejects the gamified-habit-tracker aesthetic (no streaks, badges, or confetti), the soft-gradient wellness-app look (no pastel cards, no stock-calm iconography), the dense reference-site clutter of older religious sites, and the card-grid news-feed treatment that would flatten 503 stories into interchangeable content units.

**One system, two registers.** The reading app itself (Library, Journey, Story, Chapter, Character) is product register: quiet, consistent, task-focused. The signed-out surfaces (Landing, Login, Signup) are brand register: the same exact tokens — Ink Maroon, Marigold Saffron, Paper, Charter, no shadows — composed at a different pace (full-bleed photography, one idea per screen, slow scroll choreography). The two never diverge in palette or type; only in composition and rhythm. A visitor should never feel like they walked from one product into a different one when they sign in. The one asymmetry: the product register can also run on Kajal, the brand register's dark ground, when a signed-in reader chooses it — see "Dark Theme" under Colors.

**Key Characteristics:**
- One serif typeface for the entire system — no display/body split, no sans-serif anywhere
- Flat by design: zero shadows, all depth from background tone and 1px hairlines
- Two named accents (maroon "ink", saffron "marigold") used with restraint, never both at full saturation on the same element
- A single signature pattern — the warm-filled, quietly bordered "significance" callout — reserved for the app's core promise (dharmic meaning, not just plot)
- Muted, dashed, or reduced-opacity treatments for "planned"/not-yet-written content, so the full catalog stays visible without competing with what's actually readable

## 2. Colors

The palette reads as manuscript, not screen: warm paper, ink-dark text, two ritual accents used sparingly against a field of quiet neutrals.

### Primary
- **Ink Maroon** (`#7a2e2e`): the app's single strongest color — primary buttons, active nav state, section titles, chapter-title drop caps, progress fill. Reads as dried ink or oxblood, not a corporate red.
- **Ink Maroon, Deep** (`#5f2323`): hover/active state for maroon surfaces only. Never used at rest.

### Secondary
- **Marigold Saffron** (`#b8741a`): the "offering" accent — hover/active borders on cards, the active nav underline, the significance/dharma heading color. Used as a marker of meaning, never as a large fill. This value is for borders, fills, and large-text/icon use only — see the Named Rule below for small text.
- **Marigold Saffron, Text** (`#8d5914`): a darkened variant of Saffron reserved for small text specifically — collection labels, source attributions, significance/recap headings, journey state labels. `#b8741a` reads at 3.2–3.8:1 against Paper/Paper Raised/Marigold Wash, short of the 4.5:1 WCAG AA floor for text under 18px; this value clears 5:1 against all three while staying recognizably the same hue.
- **Marigold Wash** (`#f7ecd9`): the tint version of saffron, used only as a background — significance callouts, dharma cards, completed-story states in My Journey. This is the one place color covers real surface area, and it's reserved for content the system wants to mark as spiritually significant.

### Neutral
- **Paper** (`#faf6ee`): the base background for the entire app — body, nav bar, page canvas.
- **Paper Raised** (`#ffffff`): one step up from Paper, used for anything that needs to read as a distinct surface — cards, buttons, chips — without a shadow to do the lifting.
- **Ink** (`#2b2118`): primary text color, body copy, headings.
- **Ink Soft** (`#6b5d4f`): secondary text — descriptions, subtitles, recap text, journey stat labels.
- **Ink Faint** (`#9c8d7c`): tertiary text — sequence numbers, faint labels, placeholder-adjacent copy. Reserved for genuinely de-emphasized content, not body text.
- **Hairline** (`#e4dccc`): the only border color in the system. Every card, nav, divider, and dashed "planned" outline uses this one value.
- **Kajal** (`#17110b`): lamp-black, the soot of a burning diya. Always the landing page's ground, and — since dark mode shipped — also the reading app's `--paper` whenever a signed-in reader turns it on in Profile. On Kajal the text tiers are Paper (17:1) and Paper at 78% / 60% alpha (10.8:1 / 6.7:1), hairlines are Paper at 16% alpha, and the accent duty passes from Maroon (2:1 on Kajal, unusable) to full-strength Saffron (4.9:1) — the flame against the dark.

### Dark Theme

A per-account preference, not a system-detected one: a signed-in reader turns it on with the "Dark mode" switch under Profile → Appearance, and the choice is saved to their account (`PATCH /api/auth/me`) so it follows them across devices — it never reads `prefers-color-scheme`. The signed-out surfaces (Landing, Login, Signup) are unaffected on principle: they're only ever reached signed-out, so the preference has nothing to attach to there, and they keep their existing fixed treatments (Landing permanently dark, Login/Signup permanently light) exactly as before.

**Mechanism.** Applied as `[data-theme="dark"]` on `<html>`, set by `AuthProvider` whenever `user.theme === "dark"`. Every color token is a CSS custom property, so component CSS never branches on theme directly — a component styled with `var(--paper)` or `var(--accent)` gets the right value automatically. A tiny inline script in `index.html`'s `<head>` reads a `localStorage` cache of the last-known choice and stamps the attribute before first paint, so a returning reader never sees a flash of the light theme while `/api/auth/me` is still loading; `AuthProvider` reconciles that cache with the server's value once the account loads and keeps it in sync on every login/logout/theme change.

**Retuned tokens.** `--paper` becomes Kajal; `--paper-raised` becomes `#2a1e12` (one step up from Kajal, the dark system's only new color); `--ink`/`--ink-soft`/`--ink-faint` become Paper at 100%/78%/60%; `--hairline` becomes Paper at 16% alpha; `--saffron-wash` becomes `#3d2810`, a dark amber wash playing the same "warm, elevated, spiritually-marked" role its light counterpart plays. `--saffron-text` — the darkened small-text variant needed to clear AA against light surfaces — simply becomes full-strength `--saffron` in dark mode, since `#b8741a` already clears 4.9:1 against Kajal-family surfaces and the darkened variant would fail there. `--saffron` itself is untouched; it was already dark-ground-safe.

**The `--accent` token.** Maroon measures under 2:1 against Kajal-family surfaces — unusable as text — so every place Maroon is used as *text or a small mark directly on the page/card ground* (active nav state, section/journey/quiz-score headings, breadcrumb and chip and button-secondary text, the chapter drop cap, char-links, form errors, the "completed" journey dot, the progress-bar fill) reads from `--accent` instead of `--maroon` directly: Maroon in light mode, Saffron in dark mode. The one deliberate exception is the primary button — `background: var(--maroon)` stays literal Maroon in both themes, so the app's strongest brand color reads identically regardless of theme; a filled maroon surface with white text never had a contrast problem to begin with. This is the same "accent duty passes to Saffron on a dark ground" rule the landing page originated, now generalized into a token instead of being landing-only.

### Named Rules
**The Two-Accent Rule.** Only maroon and saffron ever carry color. No third hue enters the palette — not for success/error states, not for data viz, not for decoration. If a new state needs a color, it is expressed as an opacity or tone shift of these two, never a new hue.

**The No-Shadow Rule.** `box-shadow` does not appear anywhere in this system. Every surface distinction is a background-tone step (Paper → Paper Raised → Marigold Wash) plus a 1px Hairline border. If something needs to feel elevated, lighten its background and add the border — do not reach for a shadow.

**The Saffron Text-Contrast Rule.** `--saffron` is never used as small text color — only as a border, a fill, or on text large enough to qualify for the 3:1 large-text threshold (≥18px, or ≥14px bold). Any small uppercase label, caption, or state text that wants the saffron hue uses `--saffron-text` instead. `#b8741a` reads at 3.2–3.8:1 against Paper/Paper Raised/Marigold Wash — short of the 4.5:1 floor for text under 18px; `#8d5914` clears 5:1 against all three while staying recognizably the same hue. This rule exists because the original palette shipped with this exact violation in five places (collection labels, source attributions, significance headings, chapter/journey state text) before an audit caught it.

## 3. Typography

**Display/Body Font:** Charter, with `"Iowan Old Style", Georgia, "Times New Roman", serif` fallbacks
**Label/Mono Font:** none — labels use the same serif, smaller and letter-spaced, never a separate face

**Character:** A single literary serif carries every role in the app, from the 2rem home title to a 0.72rem collection tag. There is no second typeface anywhere — the system trusts one well-chosen serif to flex across display, body, and label duty rather than layering in a sans for "UI chrome."

### Hierarchy
- **Display** (600, 2rem, letter-spacing -0.015em): the app title on Home only. The Landing page's display text runs larger but lighter (weight 400, clamp up to ~3.1rem) since it's brand register speaking in a calm voice; see "The Landing: the atmospheric register" under Components.
- **Headline** (400, 1.6–1.7rem, line-height 1.25): story titles, chapter titles, character names — one per page, always the first thing read.
- **Title** (600, 1.15–1.3rem): collection group titles, story-card titles, journey epic titles. Section-level, not page-level.
- **Body** (400, 1.06rem, line-height 1.75, max ~65ch via `.page` max-width 42rem): the narrative reading text — the app's actual product. Line-height is deliberately generous for long-form reading.
- **Body, Secondary** (400, 0.92–0.97rem, line-height 1.7): significance-body, character-bio, recap text — same family, slightly smaller, for supporting long-form content.
- **Label** (400, 0.72–0.8rem, uppercase, letter-spacing 0.12–0.16em, `--ink-faint` or `--saffron`): collection tags, significance/recap/section headings, reader kicker. The only uppercase-tracked text in the system, reserved for structural labels, not for a repeating marketing eyebrow above every section.

### Named Rules
**The One-Face Rule.** Every size in the type scale is Charter. Introducing a sans-serif or a second display face would break the "single well-set book" feeling this system is built on.

**The First-Letter Rule.** The first paragraph of every chapter's narrative gets a 3.1em drop cap in Maroon (`.narrative p:first-child::first-letter`). This is the one decorative typographic flourish in the system — reserved for that single moment, never repeated elsewhere.

## 4. Elevation

Flat, always. There is no shadow vocabulary in this system — depth is conveyed entirely through background-tone steps (Paper → Paper Raised → Marigold Wash) and 1px Hairline borders. A card at rest and a card on hover differ only by border color (Hairline → Saffron), never by a lift or shadow. Press feedback (a 2–3% `scale()` on `:active`) reads as physical response, not elevation, and stays within this flat philosophy.

### Named Rules
**The Flat-By-Default Rule.** No `box-shadow` declarations anywhere. If a component needs to signal interactivity, animate `border-color` toward Saffron plus a subtle `:active` scale — never a lift or shadow.

## 5. Components

Every component is quiet and book-like: thin hairline borders, soft radii, zero shadow, restrained accent use. Components recede so the prose stays the focus — the way margins behave in a printed book.

### Buttons
- **Shape:** 8px radius, no border on primary, 1px Hairline border on secondary.
- **Primary:** Maroon background, white text, `0.7rem 1.3rem` padding. Full-width on mobile reader nav, auto-width at ≥30rem.
- **Hover:** background shifts to Maroon Dark (mouse only, gated behind `(hover: hover)` so touch taps don't stick).
- **Active / Press:** background stays Maroon Dark and the button scales to `0.97` over 130ms — the one physical-feedback moment in the system.
- **Focus:** 2px Saffron outline, 2px offset, on `:focus-visible` only (never on mouse click).
- **Secondary:** Paper Raised background, Maroon text, Hairline border, `0.7rem 1rem` padding — used for "back" and fallback actions next to a primary button.

### Chips
- **Style:** Paper Raised background, Maroon text, Hairline border, pill radius (999px), `0.35rem 0.85rem` padding.
- **State:** static/informational only in the current system (character tags) — no selected/filter variant exists yet. Hover border shifts to Saffron; `:active` adds a `0.96` press scale; `:focus-visible` gets the standard Saffron ring.

### Cards / Containers
- **Corner Style:** 10px radius (story cards), 8px (journey grid cards).
- **Background:** Paper Raised at rest; Marigold Wash for "completed" states (My Journey) and for the "in progress" journey card gets a persistent 1.5px Saffron border (not a stripe — the full border, matching the hover vocabulary, held permanently as a state indicator).
- **Shadow Strategy:** none — see Elevation.
- **Border:** 1px Hairline at rest, shifts to Saffron on hover (mouse only) and stays Saffron through `:active`, which also applies a `0.98` press scale. "Planned" (not-yet-written) cards use a dashed Hairline border and 0.55–0.62 opacity instead of hiding the content.
- **Internal Padding:** `1rem 1.1rem` (story cards), `0.7rem 0.8rem` (journey grid cards).

### The Significance Callout (signature component)
The system's one deliberate high-contrast pattern, used for the app's core promise: dharmic/spiritual meaning attached to every written chapter. Marigold Wash background, a quiet full 1px border in Saffron at 30% opacity, symmetric 10px radius, generous internal padding (1.2rem 1.3rem). It reads as distinct through warm fill and its uppercase Saffron label, not through a colored stripe down one edge — a one-sided accent border is a decorative tell this system deliberately avoids. The same treatment marks a character's "dharma" summary on Character pages. This component should never be reused for anything other than significance/dharma content — its visual weight is a promise about what kind of content lives inside it.

### Progress Indicators
- **Track:** 4px height, 2px radius, Hairline background.
- **Fill:** Maroon, same radius, width driven by percent complete, width transitions over 260ms ease-out if the underlying value changes in place.
- **Journey state markers:** an 8px dot per story — unread (Hairline outline), in-progress (half-filled Saffron gradient, card also gets the persistent Saffron border described above), completed (solid Maroon), planned (dashed outline, matches card treatment).

### Library Hub & Collection Pages
The Library (`/`, the app's Home) is a hub, not a flat scroll: with 503 catalogued stories across six collections, dumping all of them into one page stopped being readable well before the catalog reached its current size. The hub shows only the six collections, each as a `.collection-card` (title, the same one-line note used on the Landing index, and a written/total count plus a completed count once the reader has finished anything in it) — no story-level detail lives here. Tapping a collection opens `/library/:epicSlug`, which is where the old per-epic story list now lives: the same `.story-card`, the same section grouping (kanda/parva), the same planned/unread/in-progress/completed states, just scoped to one collection (44 to 127 stories) instead of all 503 at once. A `.breadcrumb` ("← Library") returns to the hub.

`.collection-list` is intentionally a single column, not a responsive grid — `.page` caps at 42rem for reading line-length, the same constraint every other list in the app lives within, and that width isn't enough for a second card column to actually earn its keep once the reading-width cap is respected.

Collapsing to six entries removes the one thing the old flat list gave a returning reader for free: spotting an in-progress story just by scrolling past it. A `.continue-card` at the top of the hub restores that as an explicit shortcut when a reader has an unfinished story — literal `--paper-raised` background with a persistent 1.5px Saffron border, the same "in-progress" state vocabulary Journey's cards already use, deliberately not the Marigold Wash (that fill stays reserved for significance/dharma content only, per its own Named Rule).

### Navigation
- Three-column grid (`1fr auto auto`... actually `1fr auto 1fr`, spacer / links / account), sticky to top, translucent Paper material (`rgba` + `backdrop-filter: blur(20px) saturate(180%)`, solid Paper fallback via `@supports`) — content scrolls underneath a soft frosted bar instead of a hard-edged opaque one, with a low-opacity Hairline as the only remaining division.
- Default link: Ink Soft text, 0.88rem, letter-spacing 0.04em.
- Active link: Maroon text plus a 2px Saffron underline rendered by a separate, absolutely-positioned mark element — not a static `border-bottom`. That element carries a stable `view-transition-name`, so switching tabs morphs the underline from its old position to its new one instead of snapping (see Page Transitions below). No background pill, no icon — text color and the sliding mark are the entire active-state vocabulary.
- Right-aligned account chip: a 2.1rem circle showing the signed-in user's avatar emoji, Hairline border at rest shifting to Saffron on hover/press, linking to Profile. Same interactive vocabulary as everything else — no separate treatment invented for "account."

### Engagement Flame
The nav's brand badge (and a larger showcase on My Journey, next to the reader's name) isn't a static mark for signed-in readers — its flame grows taller and shifts from a dim clay-brown ember through Saffron toward a brighter, glowing marigold as a reader completes chapters, returns on more days, and finishes quizzes (`src/components/EngagementFlame.tsx`, `computeFlameIntensity` in `server/index.js`). The bowl underneath never changes; only the flame's height, width, color, and a soft warm glow (via `drop-shadow`, intensity-scaled) respond to a single server-computed `intensity` value in `0..1`. This is a deliberate, narrow exception to PRODUCT.md's anti-reference against gamified habit trackers: there is no visible streak count, day count, quiz count, level number, or badge anywhere in the UI — the app's own brand mark simply reads as quietly alive, the way a real diya's flame would with sustained attention, rather than a dashboard bolted on beside it. If a future change is tempted to attach a number or label to this component, that's a sign it's drifted into the pattern this was written to avoid.

### Public Header (signed-out only)
A floating island pill, not a flat bar: detached from the viewport edge (`1.25rem` top margin), centered, full-pill radius, the same translucent Paper material as the app nav (`backdrop-filter: blur(20px) saturate(180%)`). Wordmark on the left (links to Landing), "Sign in" as a plain text link and "Create an account" as the standard primary button on the right, both nested inside the pill with tighter padding than the button's normal size. No tab underline, no account chip — there's no account yet. The two CTA labels here are used verbatim everywhere else on signed-out surfaces; never "Sign up," "Log in," "Get started," or any other phrasing for the same two intents.

### Auth Card
Login and Signup share one shape: a Paper Raised card, 12px radius, 1px Hairline border, centered in the viewport, `25rem` max width. Heading in Maroon, one-line subtext in Ink Soft below it, then the form. No illustration, no marketing copy inside the card — the Landing page already made the pitch; the card's only job is collecting the two or four fields it needs.

### Form Fields
Label above input, always (never a placeholder standing in for a label). Input: Paper background (one step down from the card's Paper Raised, so the field reads as a hole to fill, not another surface), 1px Hairline border, 8px radius, Saffron border plus a 2px Saffron focus-visible outline on focus. Helper text below in Ink Soft; validation errors below in Maroon. A form-level error (wrong password, duplicate email) renders as a Marigold Wash banner above the fields, not a toast — the user is still on the form and needs the message to stay put.

### Theme Switch
Profile's "Dark mode" row (Appearance section): a label + one-line description on the left (`Dark mode` / `Read by lamp-light instead of paper.` — brand voice, not a generic settings-panel string), a track-and-thumb switch on the right, `role="switch"` with `aria-checked`. Off state: Hairline-filled track, Hairline border. On state: the track and border both become `--accent` (so the switch itself previews the theme it controls — Maroon when about to go dark, Saffron when already dark and about to go light). Thumb is always Paper Raised, sliding via `transform: translateX`, never repositioned with layout properties. Press feedback is a `0.96` scale on the whole switch, matching every other pressable element, rather than a separate thumb-only animation. No new component category — it's built entirely from tokens already in the system.

### Chat Widget
The one persistent overlay in the app: a floating 🪔 toggle (bottom-right, `--z-chat` above the nav's `--z-nav`), present on every authenticated page since it's mounted once in `App.tsx` alongside the nav rather than per-route. Tapping it opens a panel in place — no navigation, no route change — holding a scrollable message list and an input row. Same flat, hairline-bordered, no-shadow vocabulary as every other surface: the panel reads as raised through a border and a `--paper-raised` fill, not elevation. Assistant replies sit in a plain `--paper` bubble with a hairline border; the reader's own messages sit in a right-aligned bubble that stays literal `--maroon` with white text in both themes — the same "solid fill, white text" exception `.button-primary` already carries, since full-strength Saffron (dark mode's `--accent`) under white text falls short of 4.5:1. A three-dot "thinking" indicator reuses the existing `skel-pulse` keyframe rather than a spinner. Below a ~26rem viewport the panel goes full-height instead of a small anchored box, flush with the top edge (radius removed from the top corners only) so nothing from the nav shows through its own rounding — the same "this surface owns the viewport" shape the auth-loading gate uses elsewhere. The empty state offers three tappable example questions styled as `.chip`, the same static-tag component already used for character tags, rather than a new pattern. The assistant itself only answers from the app's own catalog and written chapters (grounded via a lightweight keyword match, not full RAG) plus honestly-caveated general knowledge — never fabricated certainty about a variant tradition, matching the "Editorial honesty over false authority" design principle.

### The Landing: the atmospheric register
The signed-out landing page runs a deliberately different rhythm from everything else in the app: extremely minimal, one idea per screen, and fully dark — the whole page sits on Kajal so the photography and the quiet Paper text share one continuous night, and the full-bleed images melt into the ground at their edges instead of ending at hard seams. Same single serif, same honesty; the accent on this ground is Saffron (see the Kajal entry under Colors). Its pieces:

- **Hero.** One full-viewport photograph (lit diyas against dark stone, credited), a soft top-and-bottom Ink-tinted scrim, and one line of Paper-colored serif in the lower left: "You have heard these stories before." with an italic sub-line. Two quiet CTAs. The nav is absolute over the hero (light wordmark, "Sign in" text link, "Create an account" outline pill) and simply scrolls away; the page body carries the CTAs from there on.
- **Statement.** A near-full-viewport centered section on Kajal: one large light-weight serif thought in Paper (18ch max) and one short supporting paragraph. Nothing else on the screen.
- **The held section.** A full-viewport photograph (temple pillars at Lepakshi, credited) that pins for about 1.6 viewports while two lines exchange: "Every chapter is told twice." gives way to "Once as story, once as meaning." The photograph slowly closes in (scale 1 to 1.08) across the pin. Under reduced motion the section does not pin and both lines simply sit stacked, visible.
- **Proof.** The one section that shows rather than tells: a real excerpt from a real written chapter ("What happened," an italic pull-quote) sits directly above the app's actual `.significance` callout ("Why it matters"), re-skinned for the Kajal ground (`#3d2810` fill, the dark theme's `--saffron-wash` value, hardcoded since this page runs outside the token system) rather than invented. The two kickers perform the Positioning line ("what happened... why it matters") literally instead of restating it in marketing copy. A small citation underneath names the source chapter and states plainly that it's unedited. No photograph in this section; the real product content is the imagery.
- **Invite.** A short, direct address to a reader who may not know any of these stories yet, answering the Users note in PRODUCT.md (fragments half-remembered, or nothing at all) without ever using the word "diaspora" or turning it into a demographic pitch. Same centered, one-idea shape as Statement but pitched quieter: a smaller headline scale (`clamp(1.5rem, 2.6vw, 2.1rem)` vs Statement's larger `clamp(1.9rem, 4vw, 3.1rem)`), because this beat is intimate rather than declarative. Placed right after Proof so the page moves from "here is what it's actually like" to "and yes, it's for you too" before showing the library's full breadth in Index.
- **Index.** The six collections as a quiet ruled list (name, one-line note, real count), not cards, not a bento. Paper names on Kajal, hairlines at 16% Paper alpha; hover shifts the name to Saffron. The honest catalog note (503 catalogued, 312 written) sits below at 60% Paper alpha.
- **Close + footer.** One centered line, then the light-on-dark CTA pair (Paper-filled button with Maroon text, underlined light link — the same vocabulary as the hero), then the draft-status note and the photo credits.

Both photographs are swappable art slots: replace the files under `public/images/` and the page re-skins without touching code.

### Landing Motion (Lenis + GSAP ScrollTrigger)
The landing page is the only surface in the app with scroll-driven choreography, and it earns it by rarity (seen once at signup, maybe again after logout). The vocabulary, all of it slow and quiet by instruction:

- **Smooth scroll:** Lenis (duration 1.2) drives the page; ScrollTrigger syncs off Lenis's scroll events via the GSAP ticker.
- **Reveals:** fade-and-rise, `opacity 0 / y ~24px` resolving over 700–900ms on `power3.out`, staggered 120–140ms when a section has several children. Never snappy, never bouncy.
- **Hero parallax:** the photograph drifts down 12% and scales to 1.08 while the text block lifts away faster and fades, both scrubbed to scroll position.
- **The pin:** the held section pins at `top top` for +160% of viewport height, scrubbed; the line crossfade and image zoom ride that timeline.
- **Reduced motion:** the entire system (Lenis included) is skipped when `prefers-reduced-motion: reduce` matches, before anything initializes. All content is visible by default in plain CSS, so with motion off the page is simply a calm static document; the two held lines overlap for the crossfade only inside a `prefers-reduced-motion: no-preference` media query.

The app's own pages keep their existing lighter system (`.enter`, `.enter-stagger`, the 170ms View Transitions); GSAP and Lenis never load into the reading flow's behavior.

### Real Photography
Two real, credited photographs from Unsplash (self-hosted under `public/images/`, not hotlinked), chosen because they're authentic to this content — devotional lamps, a real Hindu temple's carved pillars — not generic stock standing in for "spiritual" or "premium." Credits are consolidated in the landing footer, linking each photographer's profile; this is the one context where a photo credit is warranted, per the standing rule that credits are only for real photographers on real photos, never decorative pseudo-captions.

### Page Transitions
Every internal navigation (`<Link viewTransition>` / `navigate(to, { viewTransition: true })`, React Router 7's native wrapper around the browser's View Transitions API) crossfades the outgoing and incoming page instead of hard-cutting. One uniform duration, `--duration-page: 170ms`, on `var(--ease-out)` — tuned to the *reader's* chapter-to-chapter navigation, the highest-frequency route change in the app, since a fast crossfade also reads fine on pages visited only occasionally but a leisurely one would drag on the reader. `prefers-reduced-motion` disables the transition's own animation entirely (content still swaps, just without motion); it does not touch the `.enter`/`.enter-stagger` content-settle animations that follow.

**The nav's sliding active-indicator is the one place a genuine shared-element morph happens reliably.** A per-story or per-chapter title morph (card → detail header) was considered and deliberately rejected: this app fetches page data in a `useEffect` that runs after the transition's "new" snapshot is already captured, so the destination would only ever show its loading skeleton at snapshot time — the morph would silently never fire. Shipping it would have been motion that only sometimes works, which is worse than not shipping it. The nav indicator has no such problem: which tab is active is synchronous with the route, not dependent on a fetch, so its transition fires every time.

**Story-to-story navigation is the one deliberate exception to the uniform `--duration-page`.** Moving from one story to another (a story card, the Continue Reading card, a Journey entry, a character's "Appears in" link) is a real change of place, not the high-frequency flip chapter-to-chapter nav is — it earns a slower, weightier root-level crossfade: `--duration-story: 380ms`, fading with a soft scale (0.97 ↔ 1.025), a small vertical drift, and a touch of blur, still on `var(--ease-out)`. `src/storyTransition.ts`'s `markStoryTransition()` sets `data-vt="story"` on `<html>` synchronously in the triggering Link's `onClick`, before React Router's own `startViewTransition()` call fires; `html[data-vt="story"]::view-transition-old(root)` / `::view-transition-new(root)` selectors in `index.css` then override the baseline animation only for that one navigation, leaving chapter nav, tab switches, and everything else untouched. Chapter-to-chapter navigation and links that merely look like story cards but go elsewhere (the Quizzes list, which opens a quiz, not a story) intentionally keep the fast, uniform crossfade — this is a scoped, named exception, not a general slowdown of navigation.

### Motion & Interaction States
Every transition in the system draws from two custom curves — never a bare CSS `ease`/`linear` default:
- `--ease-out: cubic-bezier(0.23, 1, 0.32, 1)` for anything entering, exiting, or responding to a tap.
- `--ease-in-out: cubic-bezier(0.77, 0, 0.175, 1)` reserved for on-screen movement (unused today; no element currently repositions).

Durations stay under 300ms everywhere except one named exception: 130ms press feedback, 170ms page transitions, 180ms hover/color swaps, 220ms general transitions, 260ms entrances, and 380ms for story-to-story navigation specifically (see Page Transitions above) — a deliberately slower, weightier crossfade for a real change of place, not a high-frequency flip. `ease-in` is never used — it delays the moment the user is watching. Large display/headline text also carries slightly negative letter-spacing (`-0.01` to `-0.015em`) rather than the loose positive tracking it started with — Apple's optical-sizing rule: big type wants to tighten, small type wants to open up, never one fixed value for every size.

- **Press feedback:** every pressable element (buttons, story cards, journey cards, chips) scales to 0.96–0.985 on `:active`. Nothing in the system scales from `0`; there's nothing to scale from since nothing pops in from nothing.
- **Hover is mouse-only:** every `:hover` rule is gated behind `@media (hover: hover) and (pointer: fine)` so a tap on touch doesn't leave a phantom hover state stuck on screen.
- **Page entrances:** `.enter` (fade + 8px rise, 260ms) marks page headers and hero content once real data has replaced the loading skeleton, on every page including the reader — it's what softens the skeleton→content swap that happens just after each page transition settles. `.enter-stagger` cascades list children in with a 40ms step, capped at six explicit delays.
- **Loading states:** skeleton blocks shaped like the real content (title bar, story-card blocks, paragraph lines), pulsing opacity 0.5↔1 over 1.6s — never a spinner or a bare "Loading…" line floating in empty space. Each skeleton container carries `role="status" aria-busy="true"` with a visually-hidden label; the placeholder blocks themselves are `aria-hidden`.
- **Reduced motion:** a single global override collapses every animation and transition to near-zero duration when `prefers-reduced-motion: reduce` is set, plus a dedicated override that disables the View Transition's own crossfade animation specifically. State still changes; it just stops moving to get there.

## 6. Do's and Don'ts

### Do:
- **Do** keep every surface distinction to a tone step (Paper/Paper Raised/Marigold Wash) plus a 1px Hairline border — that is the entire depth system.
- **Do** reserve the Marigold Wash treatment exclusively for significance/dharma content; it is a semantic marker, not a decorative card style.
- **Do** keep "planned"/coming-soon content visible at reduced opacity and dashed borders rather than hiding it, so the full catalog scope always reads.
- **Do** use Charter (or its serif fallback stack) for every text role, from the 2rem display title down to 0.72rem labels — one voice, many sizes.
- **Do** pair every hover with a `:focus-visible` equivalent — a 2px Saffron outline, 2px offset — and every card/button with a subtle `:active` press scale (0.96–0.985). Motion stays under 300ms, built on the two custom cubic-bezier curves, never a bare CSS default and never `ease-in`.
- **Do** show skeleton placeholders shaped like the real content while loading, with an `aria-busy` region and a visually-hidden status label for screen readers.
- **Do** wrap every internal navigation in a View Transition (`<Link viewTransition>` / `navigate(to, { viewTransition: true })`) at the single shared `--duration-page: 170ms`, tuned to the reader's high-frequency chapter navigation so the same value stays comfortable everywhere else too — except story-to-story navigation, which deliberately uses the slower `--duration-story: 380ms` via `markStoryTransition()` (see Page Transitions above).
- **Do** give large display/headline text slightly negative letter-spacing (`-0.01` to `-0.015em`); leave body and label text at their existing values. Tracking is size-specific, never one number for the whole scale.
- **Do** use one CTA label per intent, everywhere it appears: "Create an account" for signup, "Sign in" for login. Never introduce a synonym ("Get started," "Sign up," "Log in") for an intent that already has a label.
- **Do** show real numbers and real content in marketing copy — the Landing page states the actual catalog size (503 stories, 312 written) and quotes an actual chapter's significance text, not an invented statistic or a fabricated testimonial.
- **Do** use `--saffron-text` (`#8d5914`), never `--saffron` (`#b8741a`), for any small text under 18px. Check new saffron-colored text against this rule before shipping — it's the specific mistake that shipped five times before an audit caught it.
- **Do** let the Landing page's brand register run at its own pace (full-bleed photography, one idea per screen, Lenis + GSAP scroll choreography) — composition, pacing, and scale are where brand register is allowed to diverge from product register; palette, type family, and the No-Shadow Rule are not.
- **Do** self-host real photography under `public/images/` (never hotlink to a third-party CDN) and credit the photographer by name, linked to their profile, whenever an image is a real photo rather than an illustration.
- **Do** keep the signed-out surfaces theme-fixed regardless of any signed-in reader's preference: Landing is always dark, Login/Signup are always light. Dark mode is an authenticated, per-account choice (Profile → Appearance) — never a `prefers-color-scheme` read, never mid-page theme flips. See "Dark Theme" under Colors.
- **Do** route new color usage through the semantic tokens (`--paper`, `--ink`, `--accent`, etc.), never a raw hex or an untokenized `rgba()`, so it themes correctly for a dark-mode reader automatically. If a value must stay fixed regardless of theme (the primary button's Maroon fill, anything on the landing page), that's a deliberate exception — say so in a comment, don't leave it looking like an oversight.
- **Do** give every `<button>` an explicit or inherited text color. The reset relies on `button { color: inherit; }`; a component that skips setting its own color inherits whatever the parent provides, which is why this rule matters — before it was added, `.quiz-choice` silently rendered black-on-black in dark mode, invisible in a way light mode's black-on-white accidentally never exposed.

### Don't:
- **Don't** introduce a third accent hue. Maroon and Saffron are the entire color vocabulary; a new state is a tone or opacity shift of one of the two, never a new color.
- **Don't** add `box-shadow` anywhere. This system reads as flat manuscript pages, not lifted UI chrome.
- **Don't** attempt a shared-element morph (e.g. a card title flying into a detail header) for anything whose destination content loads async. This app's page data fetches in a `useEffect` that runs after the View Transition's snapshot is taken, so the destination is always still its loading skeleton at that instant — the morph would silently never fire. Reserve `view-transition-name` for state that's synchronous with the route, like the nav's active indicator.
- **Don't** use a colored `border-left`/`border-right` stripe as a callout or card-state accent. This was the system's one early misstep (the original significance callout and the "in progress" journey card both did this) — significance content is now marked by warm fill and a quiet full border, and "in progress" by a persistent full Saffron border, not a one-edge stripe.
- **Don't** turn this into a gamified habit tracker — no streaks, badges, confetti, or achievement mechanics; My Journey tracks progress the way a bookmark does, not the way a fitness app does.
- **Don't** use the soft-gradient, pastel-card, stock-calm aesthetic of a generic meditation/wellness app.
- **Don't** flatten the catalog into a dense, uniform card grid the way a news/blog feed would — collection groupings, sequence numbers, and varied card states (planned/unread/in-progress/completed) all exist to keep the sense of a structured, physical library.
- **Don't** stack uppercase-tracked labels above every section as a repeating marketing eyebrow — the label style exists for structural tags (collection name, significance heading), not decoration.
- **Don't** leave a `:hover` rule ungated by `@media (hover: hover)` — an ungated hover sticks on screen after a touch tap.
- **Don't** use the current `public/favicon.svg` (a generic purple abstract mark) as a brand reference — it predates this design system and should be replaced with something drawn from the Ink/Marigold palette.
- **Don't** fabricate testimonials, "trusted by" logos, or precise-sounding statistics on the Landing page. This is a personal project with no user base to cite yet; honesty about scale (503 catalogued, 312 written) is the brand's own stated principle, not just a marketing-copy rule.
- **Don't** use an em dash anywhere in user-visible copy. Restructure the sentence with a period or comma instead.
- **Don't** reach for a stock photo or a fake div-built "product screenshot" to fill a visual slot. The Landing hero uses a simple hand-drawn line-art mark instead, and the "significance" demo section reuses the real `.significance` component with a real quoted excerpt — both because generic stock photography of unrelated subjects would misrepresent sacred content, not because illustration is the house style.
