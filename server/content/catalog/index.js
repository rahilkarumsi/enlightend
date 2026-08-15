import { ramayana } from "./ramayana.js";
import { mahabharata } from "./mahabharata.js";
import { krishna } from "./krishna.js";
import { shiva } from "./shiva.js";
import { devi } from "./devi.js";
import { sages } from "./sages.js";
import { ramayanaExpansion } from "./ramayana-expansion.js";
import { mahabharataExpansion, mahabharataExpansion2 } from "./mahabharata-expansion.js";
import { krishnaExpansion } from "./krishna-expansion.js";
import { shivaExpansion } from "./shiva-expansion.js";
import { deviExpansion } from "./devi-expansion.js";
import { sagesExpansion } from "./sages-expansion.js";

// The full story catalog: every story the app knows about, whether or not
// it has prose content yet. seed.js is the only place that cares whether a
// matching content module exists (server/content/stories/*.js); everything
// else — the DB, the API, the frontend — just sees "stories," some with
// zero chapters (content_status "planned").
//
// The *-expansion files are the July 2026 batch: entries generated in one
// pass, every one carrying an unverified-sourcing review flag. They sort
// after each collection's original sections via higher sectionSequence
// values. See CONTENT_NOTES.md.
export const catalog = [
  ...ramayana,
  ...ramayanaExpansion,
  ...mahabharata,
  ...mahabharataExpansion,
  ...mahabharataExpansion2,
  ...krishna,
  ...krishnaExpansion,
  ...shiva,
  ...shivaExpansion,
  ...devi,
  ...deviExpansion,
  ...sages,
  ...sagesExpansion,
];
