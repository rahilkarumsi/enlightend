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
  saffron-wash: "#f7ecd9"
  hairline: "#e4dccc"
typography:
  display:
    fontFamily: "Charter, 'Iowan Old Style', Georgia, 'Times New Roman', serif"
    fontSize: "2rem"
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: "0.02em"
  headline:
    fontFamily: "Charter, 'Iowan Old Style', Georgia, 'Times New Roman', serif"
    fontSize: "1.7rem"
    fontWeight: 400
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
---

# Design System: enlightend

## 1. Overview

**Creative North Star: "The Temple Threshold"**

enlightend is the moment of stepping from ordinary life into sacred space — not through ceremony or gatekeeping, but through an open, unhurried doorway. The visual system is built around a warm paper ground, ink-dark text, and two accents drawn straight from ritual life: maroon like dried ink or oxblood, saffron like marigold offerings. Nothing about the interface postures as an institution; it reads instead like a well-bound book someone has trusted you with.

The system is deliberately quiet. There are no shadows anywhere in the app — depth comes from tone shifts (paper → paper-raised → saffron-wash) and hairline borders, never elevation tricks. Typography carries almost the entire weight of the hierarchy: one serif family, Charter, used at every size from the 2rem home title down to 0.72rem collection labels, so the app never feels like it's borrowing a second voice.

This explicitly rejects the gamified-habit-tracker aesthetic (no streaks, badges, or confetti), the soft-gradient wellness-app look (no pastel cards, no stock-calm iconography), the dense reference-site clutter of older religious sites, and the card-grid news-feed treatment that would flatten 152 stories into interchangeable content units.

**Key Characteristics:**
- One serif typeface for the entire system — no display/body split, no sans-serif anywhere
- Flat by design: zero shadows, all depth from background tone and 1px hairlines
- Two named accents (maroon "ink", saffron "marigold") used with restraint, never both at full saturation on the same element
- A single signature pattern — the left-bordered, saffron-washed "significance" callout — reserved for the app's core promise (dharmic meaning, not just plot)
- Muted, dashed, or reduced-opacity treatments for "planned"/not-yet-written content, so the full catalog stays visible without competing with what's actually readable

## 2. Colors

The palette reads as manuscript, not screen: warm paper, ink-dark text, two ritual accents used sparingly against a field of quiet neutrals.

### Primary
- **Ink Maroon** (`#7a2e2e`): the app's single strongest color — primary buttons, active nav state, section titles, chapter-title drop caps, progress fill. Reads as dried ink or oxblood, not a corporate red.
- **Ink Maroon, Deep** (`#5f2323`): hover/active state for maroon surfaces only. Never used at rest.

### Secondary
- **Marigold Saffron** (`#b8741a`): the "offering" accent — collection labels, source attributions, hover borders on cards, the active nav underline, and the left-border/heading color on every significance and dharma callout. Used as a marker of meaning, never as a large fill.
- **Marigold Wash** (`#f7ecd9`): the tint version of saffron, used only as a background — significance callouts, dharma cards, completed-story states in My Journey. This is the one place color covers real surface area, and it's reserved for content the system wants to mark as spiritually significant.

### Neutral
- **Paper** (`#faf6ee`): the base background for the entire app — body, nav bar, page canvas.
- **Paper Raised** (`#ffffff`): one step up from Paper, used for anything that needs to read as a distinct surface — cards, buttons, chips — without a shadow to do the lifting.
- **Ink** (`#2b2118`): primary text color, body copy, headings.
- **Ink Soft** (`#6b5d4f`): secondary text — descriptions, subtitles, recap text, journey stat labels.
- **Ink Faint** (`#9c8d7c`): tertiary text — sequence numbers, faint labels, placeholder-adjacent copy. Reserved for genuinely de-emphasized content, not body text.
- **Hairline** (`#e4dccc`): the only border color in the system. Every card, nav, divider, and dashed "planned" outline uses this one value.

### Named Rules
**The Two-Accent Rule.** Only maroon and saffron ever carry color. No third hue enters the palette — not for success/error states, not for data viz, not for decoration. If a new state needs a color, it is expressed as an opacity or tone shift of these two, never a new hue.

**The No-Shadow Rule.** `box-shadow` does not appear anywhere in this system. Every surface distinction is a background-tone step (Paper → Paper Raised → Marigold Wash) plus a 1px Hairline border. If something needs to feel elevated, lighten its background and add the border — do not reach for a shadow.

## 3. Typography

**Display/Body Font:** Charter, with `"Iowan Old Style", Georgia, "Times New Roman", serif` fallbacks
**Label/Mono Font:** none — labels use the same serif, smaller and letter-spaced, never a separate face

**Character:** A single literary serif carries every role in the app, from the 2rem home title to a 0.72rem collection tag. There is no second typeface anywhere — the system trusts one well-chosen serif to flex across display, body, and label duty rather than layering in a sans for "UI chrome."

### Hierarchy
- **Display** (600, 2rem, letter-spacing 0.02em): the app title on Home only. The single largest text in the system.
- **Headline** (400, 1.6–1.7rem, line-height 1.25): story titles, chapter titles, character names — one per page, always the first thing read.
- **Title** (600, 1.15–1.3rem): collection group titles, story-card titles, journey epic titles. Section-level, not page-level.
- **Body** (400, 1.06rem, line-height 1.75, max ~65ch via `.page` max-width 42rem): the narrative reading text — the app's actual product. Line-height is deliberately generous for long-form reading.
- **Body, Secondary** (400, 0.92–0.97rem, line-height 1.7): significance-body, character-bio, recap text — same family, slightly smaller, for supporting long-form content.
- **Label** (400, 0.72–0.8rem, uppercase, letter-spacing 0.12–0.16em, `--ink-faint` or `--saffron`): collection tags, significance/recap/section headings, reader kicker. The only uppercase-tracked text in the system, reserved for structural labels, not for a repeating marketing eyebrow above every section.

### Named Rules
**The One-Face Rule.** Every size in the type scale is Charter. Introducing a sans-serif or a second display face would break the "single well-set book" feeling this system is built on.

**The First-Letter Rule.** The first paragraph of every chapter's narrative gets a 3.1em drop cap in Maroon (`.narrative p:first-child::first-letter`). This is the one decorative typographic flourish in the system — reserved for that single moment, never repeated elsewhere.

## 4. Elevation

Flat, always. There is no shadow vocabulary in this system — depth is conveyed entirely through background-tone steps (Paper → Paper Raised → Marigold Wash) and 1px Hairline borders. A card at rest and a card on hover differ only by border color (Hairline → Saffron), never by a lift or shadow.

### Named Rules
**The Flat-By-Default Rule.** No `box-shadow` declarations anywhere. If a component needs to signal interactivity, animate `border-color` toward Saffron — that is the system's entire hover vocabulary for cards.

## 5. Components

Every component is quiet and book-like: thin hairline borders, soft radii, zero shadow, restrained accent use. Components recede so the prose stays the focus — the way margins behave in a printed book.

### Buttons
- **Shape:** 8px radius, no border on primary, 1px Hairline border on secondary.
- **Primary:** Maroon background, white text, `0.7rem 1.3rem` padding. Full-width on mobile reader nav, auto-width at ≥30rem.
- **Hover / Active:** background shifts to Maroon Dark. No transform, no shadow — a flat color swap only.
- **Secondary:** Paper Raised background, Maroon text, Hairline border, `0.7rem 1rem` padding — used for "back" and fallback actions next to a primary button.

### Chips
- **Style:** Paper Raised background, Maroon text, Hairline border, pill radius (999px), `0.35rem 0.85rem` padding.
- **State:** static/informational only in the current system (character tags) — no selected/filter variant exists yet.

### Cards / Containers
- **Corner Style:** 10px radius (story cards), 8px (journey grid cards).
- **Background:** Paper Raised at rest; Marigold Wash for "completed" states (My Journey).
- **Shadow Strategy:** none — see Elevation.
- **Border:** 1px Hairline at rest, shifts to Saffron on hover/active (120ms ease transition, the system's one and only motion rule). "Planned" (not-yet-written) cards use a dashed Hairline border and 0.55–0.62 opacity instead of hiding the content.
- **Internal Padding:** `1rem 1.1rem` (story cards), `0.7rem 0.8rem` (journey grid cards).

### The Significance Callout (signature component)
The system's one deliberate high-contrast pattern, used for the app's core promise: dharmic/spiritual meaning attached to every written chapter. Marigold Wash background, 4px Saffron left border, asymmetric corners (`0 10px 10px 0` — flush against its own accent border, rounded away from it), generous internal padding (1.2rem 1.3rem). The same treatment (with a slightly lighter footprint) marks a character's "dharma" summary on Character pages. This component should never be reused for anything other than significance/dharma content — its visual weight is a promise about what kind of content lives inside it.

### Progress Indicators
- **Track:** 4px height, 2px radius, Hairline background.
- **Fill:** Maroon, same radius, width driven by percent complete.
- **Journey state markers:** an 8px dot per story — unread (Hairline outline), in-progress (half-filled Saffron gradient), completed (solid Maroon), planned (dashed outline, matches card treatment).

### Navigation
- Centered link row, sticky to top, Paper background, 1px Hairline bottom border.
- Default link: Ink Soft text, 0.88rem, letter-spacing 0.04em, transparent 2px bottom border.
- Active link: Maroon text, Saffron 2px bottom border. No background pill, no icon — text and underline color are the entire active-state vocabulary.

## 6. Do's and Don'ts

### Do:
- **Do** keep every surface distinction to a tone step (Paper/Paper Raised/Marigold Wash) plus a 1px Hairline border — that is the entire depth system.
- **Do** reserve the Marigold Wash + Saffron-left-border treatment exclusively for significance/dharma content; it is a semantic marker, not a decorative card style.
- **Do** keep "planned"/coming-soon content visible at reduced opacity and dashed borders rather than hiding it, so the full catalog scope always reads.
- **Do** use Charter (or its serif fallback stack) for every text role, from the 2rem display title down to 0.72rem labels — one voice, many sizes.
- **Do** keep hover/active feedback to a color swap (border → Saffron, button bg → Maroon Dark) at 120ms ease — no transform, no shadow.

### Don't:
- **Don't** introduce a third accent hue. Maroon and Saffron are the entire color vocabulary; a new state is a tone or opacity shift of one of the two, never a new color.
- **Don't** add `box-shadow` anywhere. This system reads as flat manuscript pages, not lifted UI chrome.
- **Don't** turn this into a gamified habit tracker — no streaks, badges, confetti, or achievement mechanics; My Journey tracks progress the way a bookmark does, not the way a fitness app does.
- **Don't** use the soft-gradient, pastel-card, stock-calm aesthetic of a generic meditation/wellness app.
- **Don't** flatten the catalog into a dense, uniform card grid the way a news/blog feed would — collection groupings, sequence numbers, and varied card states (planned/unread/in-progress/completed) all exist to keep the sense of a structured, physical library.
- **Don't** stack uppercase-tracked labels above every section as a repeating marketing eyebrow — the label style exists for structural tags (collection name, significance heading), not decoration.
- **Don't** use the current `public/favicon.svg` (a generic purple abstract mark) as a brand reference — it predates this design system and should be replaced with something drawn from the Ink/Marigold palette.
