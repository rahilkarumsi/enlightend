# Content review notes

**All narrative and significance text in `server/content/` is a first draft written by an AI. It must be reviewed and corrected by a knowledgeable human before being shown to real users.** This file lists the specific places where I was uncertain, where tellings differ, or where an editorial choice was made that a reviewer should consciously accept or reverse.

## Status at a glance

The catalog (`server/content/catalog/`) now describes **152 stories** across 6 collections (Ramayana, Mahabharata, Krishna & the Bhagavata Purana, Shiva & the Shiva Purana, Devi & the Devi Mahatmyam, Sages & Devotees). Of those, **12 have full prose content** (`content_status: "generated"`) — the original 8 Ramayana stories plus 4 new Kishkindha Kanda stories added in this pass — and **140 are catalogued but not yet written** (`content_status: "planned"`, zero chapters, shown in the app as "Coming soon"). Nothing has been marked `"reviewed"` yet; that status is set by a human via `npm run review -- <story-id>` (see `server/mark-reviewed.js`) and survives future reseeds.

Every catalog entry also carries a `reviewFlag` field where relevant — a short, specific note on sourcing or sensitivity. **22 entries carry a flag**; the full list is below, roughly in priority order. Un-flagged does not mean uncontroversial — it means nothing rose to the level of needing a specific warning beyond the general caution that this is all unverified AI-drafted content.

## Editorial choices a reviewer should ratify

- **Name spellings.** The app uses "Ram" and "Lakshman" (common North Indian usage) rather than Valmiki's Sanskrit "Rama"/"Lakshmana." The alias system links both spellings, but body text should be checked for consistency, and you may prefer IAST or Sanskrit forms throughout.
- **Story order.** "Hanuman's Leap to Lanka" is placed first on the Home screen (before Ram's birth), per the original product spec. This mirrors the tradition of reading the Sundara Kanda first as an auspicious standalone, but it is out of chronological order; a one-line note explaining this to first-time readers might help.
- **Ramayana bundling.** The original 8 stories each bundle several of the granular episodes the user's catalog names individually (e.g. "Ram's Birth and Youth" covers 7 separate named episodes — see its catalog `description` field for the full list of what it covers). This was a deliberate choice to preserve the existing, already-reviewed-in-spirit prose rather than fragment it. New Ramayana content added in this pass (the Kishkindha Kanda gap) follows the same bundling instinct where episodes are short and closely linked (e.g. "Kabandha and Shabari" as one story), and goes one-to-one where an episode carries real independent weight (e.g. "The Fall of Vali" as its own story).
- **Compression.** Even the bundled stories compress many sargas. Major omissions from the original 8 stories include: Rishyashringa's backstory (now cataloged as its own planned story), most of Bala Kanda's genealogies, most named warriors on both sides of the war, and the entire Uttara Kanda (now cataloged as 7 planned stories, all flagged).
- **New seam between stories 1 and 12.** "Sampati's Guidance" (new) ends right where "Hanuman's Leap to Lanka" (existing, unchanged) begins — both touch Sampati's arrival, since the older story's opening paragraph briefly recaps it. This is a deliberate, acknowledged overlap rather than a contradiction, but a future editing pass could trim the older story's opening now that the fuller prequel exists.

## Priority fact-check list (all 22 flagged entries)

**Ramayana — Vali and the Uttara Kanda (highest priority given explicit instruction to flag these):**
1. **The Fall of Vali** (new story, Kishkindha Kanda) — Vali's killing from concealment is among the most debated ethical episodes in the whole epic. This retelling gives Vali's accusation and Ram's defense deliberately comparable length and force rather than resolving the question. Reviewer should weigh whether that balance is right for the app.
2. **Ram and Sita's Return and Coronation** (existing story, ch. 1) — the agni pariksha (trial by fire). Unchanged from the original draft; still the single most sensitive scene in the app. See the extended note further down.
3. **The entire Uttara Kanda** (7 planned stories: Rise of Ravana, Curse of Nalakubera, Sita's Exile to the Forest, Lava and Kusha, Sita Returns to the Earth, Hanuman's Boon of Immortality, and Hanuman's Childhood) — authorship and canonicity of the Uttara Kanda are contested across the tradition; none of this has been written yet, deliberately, so it can be fact-checked before a first draft exists rather than after. **Sita's Exile to the Forest** and **Sita Returns to the Earth** in particular need careful, non-mechanical handling — treatments vary sharply by region and sect, and some traditions omit the ending entirely.

**Mahabharata — scenes requiring dignified, non-sensationalized handling:**
4. **Draupadi's Swayamvara** (planned) — the polyandrous marriage (one wife, five husbands) is unusual even within the tradition and is explained differently across tellings.
5. **Draupadi's Question and the Attempted Disrobing** (planned) — one of the most difficult scenes in the epic.
6. **The Death of Drona** (planned) — the "Ashwatthama is dead (the elephant)" episode, a moral crux about truth-telling that the tradition itself does not fully resolve.
7. **Ashwatthama's Night Raid** (planned) — graphic content (the killing of Draupadi's sleeping children); needs careful, non-gratuitous handling.

**Krishna — theological seriousness required (per explicit instruction):**
8. **The Raas Leela** (planned) — flagged in the catalog itself as needing theologically serious treatment grounded in bhakti theology, not romantic narrative convention. This was the single sensitive-handling note called out most explicitly in the request that produced this catalog; when this story is actually written, it deserves extra editorial attention, possibly a second pass.
9. **Hayagriva** (planned) — a less commonly told episode; details should be double-checked carefully against source texts before writing.
10. **Kalki** (planned) — a prophecy of a future avatar, not a past narrative. Framing needs to make that distinction clear.

**Shiva and Devi — regional/sectarian sourcing and variant endings:**
11. **Kannappa's Devotion** (planned) — sourced from Tamil Shaiva tradition (Periya Puranam), distinct from the Sanskrit Puranic corpus.
12. **Andhaka's Redemption** (planned) — tellings genuinely disagree on whether Andhaka dies or is redeemed; the catalog flags this so the eventual writer picks deliberately rather than by default.
13. **Gayatri: The Mother of the Vedas** (planned) — central to daily liturgy; personification details vary across texts and deserve extra care.
14. **Vaishno Devi** (planned) — a later, regional devotional tradition, not classical Puranic literature; should be labeled as such in-app.
15. **Meenakshi of Madurai** (planned) — Tamil regional Puranic literature (Tiruvilaiyadal Puranam), distinct from the Sanskrit Devi Mahatmyam despite being filed in the "Devi" collection here.
16. **Renuka and Parashurama's Obedience** (planned) — a morally difficult story (a husband commanding his sons to kill their mother); needs careful, non-glorifying framing.

**Additional flags** on Mahabharata's Amba's Vow / Shakuntala / Vidura's Counsel and others are lighter-weight sourcing notes rather than sensitivity flags — see each story's `reviewFlag` field in `server/content/catalog/` directly; I've prioritized the list above rather than reproducing all 22 in full here.

## Places where tellings differ in the 8 original Ramayana stories (flagged in-text where they occur)

1. **Hanuman's curse of forgetting** (*Hanuman's Leap to Lanka*). Jambavan reminding Hanuman of his powers is Valmiki (Kishkindha Kanda 66). The explicit "curse by the sages that he would forget until reminded" is from later tradition and is included in the retelling — a reviewer may want it cut or footnoted.
2. **Ahalya** (*Ram's Birth and Youth*, ch. 3). Valmiki has her invisible and doing austerities, not turned to stone; the stone version is from later texts. The retelling follows Valmiki. Also, Valmiki's text is ambiguous about whether Ahalya recognized Indra; the retelling says she was deceived — the harsher variant exists.
3. **Sita's rebuke of Lakshman** (*The Abduction of Sita*, ch. 3). Her accusation that Lakshman desires her is authentic Valmiki but shocking to modern readers; some tellings soften it. Kept, with framing ("the poem knows they were terror speaking"). Reviewer should confirm the register.
4. **No Lakshman rekha** (*The Abduction of Sita*). The protective line is absent from Valmiki (it appears in later tellings and folk tradition). Omitted here; many readers will expect it, so consider an in-app variant note.
5. **Kumbhakarna's sleep** (*The War with Ravana*, ch. 2, and his character entry). The Saraswati-tied-tongue story is in Valmiki's Uttara Kanda; the summary here says "an old entanglement of boons," which is deliberately vague. Reviewer may want the full version or a different gloss.
6. **The healing-herb episodes** (*The War with Ravana*, ch. 3). Valmiki has TWO herb-fetching episodes (after the nagapasha binding, and after Lakshman's Shakti wound) and two distinct woundings of Lakshman. This retelling consolidates into one mountain-carrying episode placed after Indrajit's brahmastra massacre, and resolves the nagapasha with Garuda only. This is the largest structural liberty in the original draft.
7. **Ravana's death arrow** (*The War with Ravana*, ch. 5). The retelling uses Agastya's Brahmastra aimed at the heart (per common readings of Yuddha Kanda 108). Variants differ on the weapon's name and on the "amrita in Ravana's belly" detail (not used here). The Aditya Hridayam hymn from Agastya is omitted — many devotees will consider that a significant omission.
8. **Agni pariksha** (*Ram and Sita's Return and Coronation*, ch. 1) — **the single most sensitive item in the app.** The trial by fire is in Valmiki, and this retelling includes it with a significance section that presents both the traditional theology of vindication AND the tradition's own recorded discomfort. Some communities strongly prefer the "shadow Sita" (Maya Sita) framing (from later texts); others omit the episode for young audiences. A human must own this treatment. The Uttara Kanda's later exile of Sita — now cataloged, still unwritten — is what happens right after this scene, and reviewing the two together may change how this one should be framed.
9. **The squirrel and the bridge** (*Building the Bridge to Lanka*). The beloved story of the squirrel helping build the bridge is NOT in Valmiki (it is from later southern tellings, notably the Telugu Ranganatha Ramayana) and is omitted. Readers may miss it; consider a variant note.
10. **Dates, numbers, and epithets throughout.** Yojana counts, army numbers, the "sixty thousand years" of Dasharatha's age, the five-day bridge tally, and the war-day sequencing are given per common readings of the Critical/vulgate editions but were written from memory and need verification against a specific edition. **The retellings were not checked against a Sanskrit text or scholarly translation — every factual detail should be assumed unverified,** and this applies equally to the 4 new Kishkindha stories below.

## The 4 new Kishkindha Kanda stories (this pass)

- **Kabandha and Shabari** — Shabari's berries: this retelling frames her taste-testing the fruit before offering it as an act of devotion (checking for ripeness/sweetness), and Ram's acceptance as a deliberate statement that sincerity outranks social convention. This is the standard reading, but confirm the framing lands as intended rather than reading as strange to a modern audience unfamiliar with the story.
- **The Meeting with Hanuman and the Alliance with Sugriva** — no major variant concerns; the Mayavi-cave backstory of the Vali/Sugriva rift is given in Sugriva's own words and compressed.
- **The Fall of Vali** — see the priority fact-check list above. This is the single most ethically weighted piece of new content in this pass.
- **Sampati's Guidance** — see the "new seam" note above regarding overlap with the existing *Hanuman's Leap to Lanka*. Also: the cave of Svayamprabha and the fasting-to-death proposal from Angada are both in Valmiki (Kishkindha Kanda ~49–65), but compressed significantly here.

## The 58 stories added beyond the user's base catalog

The user's original catalog named 123 specific stories and asked for 150+ total, with additions clearly listed. Net, the app now has 152 catalog entries: 123 base − 29 (folded into the Ramayana's existing bundled-story structure rather than kept as separate rows) + 58 new additions. All 58 are listed here by collection; none have prose content yet except where noted.

**Ramayana (4 additions, all planned):** Hanuman's Childhood: The Boy Who Reached for the Sun · The Curse of Nalakubera · Ravana's Ten Heads: The Rise of Ravana · Hanuman's Boon of Eternal Devotion

**Mahabharata (10 additions, all planned):** The Story of Amba and Bhishma's Vow of Vengeance · Drupada's Enmity and the Birth of Draupadi · Yayati's Curse of Old Age · Shakuntala and Dushyanta · Vidura's Counsel · The Marriage of Subhadra and Arjuna · Ekachakra and the Slaying of Bakasura · Bhima Meets Hanuman in the Forest · Parikshit and the Curse of the Serpent · Janamejaya's Snake Sacrifice

**Krishna & the Bhagavata Purana (11 additions, all planned):** Akrura's Vision of the Divine · The Raas Leela: The Dance of Divine Love · The Deliverance of the Gopis' Devotion: Uddhava's Teaching · Narakasura: The Liberation of the Captive Princesses · Jarasandha: The Wrestler King · Draupadi's Akshaya Patra · Balarama's Strength · Bhasmasura: The Danger of a Careless Boon · Hayagriva · Kalki: The Avatar Yet to Come · The Departure: Krishna and the End of an Age

**Shiva & the Shiva Purana (6 additions, all planned):** Jyotirlinga: The Pillar of Fire · Bhairava: Shiva's Fierce Form and the Beheading of Brahma · Ravana and Mount Kailasha · Kannappa: The Hunter's Devotion · Shiva and Kama: The Burning of Desire · Andhaka: The Blind Demon Shiva Could Not Bring Himself to Kill

**Devi & the Devi Mahatmyam (9 additions, all planned):** Saraswati: Goddess of Wisdom · Lakshmi Emerges from the Ocean · Gayatri: The Mother of the Vedas · Kamakhya and the Shakti Peethas · Vindhyavasini · Vaishno Devi · Meenakshi of Madurai · Kanyakumari: The Virgin Goddess Who Waits · Renuka and Parashurama's Obedience. **Note:** Annapurna, Vaishno Devi, and Meenakshi are explicitly sourced to non-Devi-Mahatmyam texts (Kashi Khanda, regional devotional tradition, and Tiruvilaiyadal Puranam respectively) despite being filed under the "Devi" collection for navigation purposes — their `sourceAttribution` fields say so; don't let the collection name imply a false attribution.

**Sages & Devotees (18 additions, all planned):** Vishwamitra and Menaka · Agastya and Lopamudra · Vasishtha and the Wish-Fulfilling Cow · Rishyashringa: The Sage Who Brought the Rains · Sanatkumara and the Teaching of Narada · Ashtavakra: The Sage Who Overcame His Body · Jada Bharata: The King Who Became a Deer · Sage Bhrigu Tests the Trimurti · Kapila and the Sons of Sagara · Satyakama Jabala: Truth Above Birth · King Janaka: The Philosopher King · Uddalaka and Svetaketu: Tat Tvam Asi · Chyavana and Sukanya · Shukadeva: The Sage Who Recited the Bhagavatam · Uttanka's Quest for the Earrings · Durvasa's Wrath and King Ambarisha · Valmiki: From Hunter to Sage · Vyasa: The Author Who Became a Witness

## Character entries

- 65 characters total: the original 15 Ramayana entries, plus 50 new entries added in this pass covering the Pandavas, Kauravas, Krishna's circle, Shiva's family, the Devi's forms, and major sages — see `server/content/characters.js`.
- Relationship links and dharma summaries are interpretive, not textual. In particular, the one-line "dharma" fields for antagonists and morally complex figures (Ravana, Kaikeyi, Indrajit, Shakuni, Duryodhana, Dushasana) are editorial framings, and a reviewer should confirm the tone is appropriate for the app's reverent register — the intent throughout was to characterize honestly without either vilifying or excusing.
- **Shakuni's character entry** explicitly flags its own most speculative claim (that his scheming was multi-generational revenge for his family's starvation) as a popular-retelling variant rather than Vyasa's text — this is the one character bio with an inline FLAG FOR REVIEW, matching the treatment given to sensitive story content.
- Aliases drive automatic name-linking in the reader (see `src/components/LinkedText.tsx`). If you add aliases (e.g. "Sri Ram," "Sita Devi"), check they don't collide with common words. With 65 characters now in play, this risk is higher than it was — e.g. "Kali" (the goddess) and any future casual use of the word "kali" in prose could false-match; worth a spot check once more stories are written.
