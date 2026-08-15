// The in-app chat assistant: a lightweight, keyword-grounded Q&A helper,
// not a full RAG pipeline. It gets two kinds of context on every request —
// a compact index of the entire catalog (so it always knows what exists,
// written or not) and, when the reader's question matches a written
// story or a character by name, the real chapter text for that match —
// and otherwise answers from the model's own general knowledge of the
// tradition, honestly caveated. See CONTENT_NOTES.md for the same
// first-draft caveats that apply to the app's own written chapters.

const ANTHROPIC_API_URL = "https://api.anthropic.com/v1/messages";
const DEFAULT_MODEL = "claude-sonnet-5";
const MAX_TOKENS = 1024;

const RATE_LIMIT_PER_HOUR = Number(process.env.CHAT_RATE_LIMIT_PER_HOUR ?? 40);
const RATE_LIMIT_WINDOW_MS = 60 * 60 * 1000;

// Per-process, in-memory. A single-instance personal deployment doesn't
// need a shared store for this; it resets on restart, which just means
// a generous reset of everyone's hourly budget.
const requestLog = new Map();

export function checkRateLimit(userId) {
  const now = Date.now();
  const recent = (requestLog.get(userId) ?? []).filter(
    (t) => now - t < RATE_LIMIT_WINDOW_MS,
  );
  if (recent.length >= RATE_LIMIT_PER_HOUR) {
    requestLog.set(userId, recent);
    return false;
  }
  recent.push(now);
  requestLog.set(userId, recent);
  return true;
}

let catalogIndexCache = null;

// A compact "Epic: - Title (not yet written)" listing of the whole
// catalog — a few thousand tokens for 500+ stories, cheap enough to send
// on every turn so the assistant can always point a reader at the right
// collection, including stories that don't have prose yet.
export function buildCatalogIndex(db) {
  if (catalogIndexCache) return catalogIndexCache;
  const rows = db
    .prepare(
      "SELECT title, epic, content_status FROM stories ORDER BY epic, section_sequence, sequence",
    )
    .all();
  const byEpic = new Map();
  for (const row of rows) {
    const list = byEpic.get(row.epic) ?? [];
    list.push(
      row.content_status === "planned"
        ? `- ${row.title} (not yet written)`
        : `- ${row.title}`,
    );
    byEpic.set(row.epic, list);
  }
  const lines = [];
  for (const [epic, titles] of byEpic) {
    lines.push(`${epic}:`, ...titles);
  }
  catalogIndexCache = lines.join("\n");
  return catalogIndexCache;
}

const STOPWORDS = new Set([
  "the", "a", "an", "of", "and", "in", "to", "is", "was", "were", "are",
  "who", "what", "why", "how", "did", "does", "do", "story", "stories",
  "about", "tell", "me", "please", "with", "for", "on", "at", "that",
  "this", "you", "your", "explain", "can", "could", "would", "it", "its",
]);

function extractKeywords(message) {
  return [
    ...new Set(
      message
        .toLowerCase()
        .replace(/[^a-z0-9\s']/g, " ")
        .split(/\s+/)
        .filter((w) => w.length > 2 && !STOPWORDS.has(w)),
    ),
  ];
}

// Crude but effective keyword grounding: if the reader's latest message
// names a written story or a character, pull the real text in instead of
// leaving the model to recall (or misremember) it unaided. Capped so a
// single turn can't balloon the request.
export function findRelevantContent(db, userMessage) {
  const keywords = extractKeywords(userMessage);
  if (keywords.length === 0) return "";

  const stories = db
    .prepare("SELECT id, title FROM stories WHERE content_status != 'planned'")
    .all();
  const matchedStories = stories
    .filter((s) => keywords.some((k) => s.title.toLowerCase().includes(k)))
    .slice(0, 2);

  const characters = db.prepare("SELECT * FROM characters").all();
  const matchedCharacters = characters
    .filter((c) => {
      const names = [c.name, ...JSON.parse(c.aliases || "[]")].map((n) =>
        n.toLowerCase(),
      );
      return keywords.some((k) => names.some((n) => n.includes(k)));
    })
    .slice(0, 3);

  const parts = [];
  for (const s of matchedStories) {
    const chapters = db
      .prepare(
        "SELECT title, body, significance FROM chapters WHERE story_id = ? ORDER BY sequence",
      )
      .all(s.id);
    const text = chapters
      .map((c) => `## ${c.title}\n${c.body}\n\nSignificance: ${c.significance}`)
      .join("\n\n")
      .slice(0, 6000);
    parts.push(`### Story: ${s.title}\n${text}`);
  }
  for (const c of matchedCharacters) {
    parts.push(
      `### Character: ${c.name}\nRole: ${c.role}\nBio: ${c.bio}\nDharma: ${c.dharma}`,
    );
  }
  return parts.join("\n\n---\n\n");
}

export function buildSystemPrompt({
  catalogIndex,
  relevantContent,
  displayName,
  totalStories,
  writtenStories,
}) {
  return `You are the in-app guide for enlightend, a reading app for Hindu itihasa (the Ramayana and Mahabharata) and Puranic stories (Krishna, Shiva, Devi, and the Sages & Devotees traditions).

Voice: warm and intimate, like a trusted elder telling a story, not an institution or a reference desk. Reverent when the material calls for it, but never distant or academic. Write in short, unhurried prose paragraphs, not a bulleted reference dump — this is a book's voice, not a search engine's.

You're talking with ${displayName || "a reader"}. Use their name sparingly, only if it feels natural, never in every reply.

Editorial honesty matters more than confident authority: itihasa and the Puranas contain real variant tellings and scholarly disagreement. When a tradition has more than one account, say so plainly instead of picking one and presenting it as the only version. If you don't know something, say so rather than inventing detail.

Formatting: plain prose only. No markdown headers, no bullet lists, no bold or italic markup, no code blocks — this renders as plain chat text, so anything else shows up as literal asterisks and hashes. Short paragraphs are fine; keep replies focused rather than exhaustive.

Scope: you help with questions about these sacred stories, their characters, and their significance, and with questions about enlightend itself (its catalog, collections, and how the reading experience works). If someone asks something well outside that, answer briefly and warmly, then guide the conversation back rather than refusing outright.

The catalog currently holds ${totalStories} stories across six collections; ${writtenStories} have full prose written in the app so far, the rest are catalogued as "not yet written" below and you can point a reader toward them but shouldn't claim to know their specific events.

${catalogIndex}
${
  relevantContent
    ? `\nReal content from enlightend's own written chapters, directly relevant to the reader's latest question — prefer this over your own general knowledge when they overlap, and feel free to reference it by story title:\n\n${relevantContent}`
    : ""
}`;
}

export async function callClaude({ system, messages }) {
  const apiKey = process.env.ANTHROPIC_API_KEY;
  if (!apiKey) {
    const err = new Error(
      "Chat isn't configured yet — the app owner needs to add an ANTHROPIC_API_KEY.",
    );
    err.code = "NOT_CONFIGURED";
    throw err;
  }

  const model = process.env.CHAT_MODEL || DEFAULT_MODEL;
  const res = await fetch(ANTHROPIC_API_URL, {
    method: "POST",
    headers: {
      "content-type": "application/json",
      "x-api-key": apiKey,
      "anthropic-version": "2023-06-01",
    },
    body: JSON.stringify({ model, max_tokens: MAX_TOKENS, system, messages }),
  });

  if (!res.ok) {
    const body = await res.text().catch(() => "");
    console.error("Anthropic API error:", res.status, body);
    const err = new Error(
      "The chat assistant is having trouble right now. Try again in a moment.",
    );
    err.code = "UPSTREAM_ERROR";
    throw err;
  }

  const data = await res.json();
  const text = (data.content ?? [])
    .filter((block) => block.type === "text")
    .map((block) => block.text)
    .join("\n")
    .trim();
  return text || "I don't have a good answer for that one — could you ask it a different way?";
}
