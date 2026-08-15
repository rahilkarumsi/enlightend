import { ramayana } from "./ramayana.js";
import { mahabharata } from "./mahabharata.js";
import { krishna } from "./krishna.js";
import { shiva } from "./shiva.js";
import { devi } from "./devi.js";
import { sages } from "./sages.js";

// The full story catalog: every story the app knows about, whether or not
// it has prose content yet. seed.js is the only place that cares whether a
// matching content module exists (server/content/stories/*.js); everything
// else — the DB, the API, the frontend — just sees "stories," some with
// zero chapters (content_status "planned").
export const catalog = [
  ...ramayana,
  ...mahabharata,
  ...krishna,
  ...shiva,
  ...devi,
  ...sages,
];
