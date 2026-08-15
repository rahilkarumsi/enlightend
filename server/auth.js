import { randomBytes, scryptSync, timingSafeEqual } from "node:crypto";

const SESSION_COOKIE = "enlightend_session";
const SESSION_TTL_MS = 30 * 24 * 60 * 60 * 1000; // 30 days

export function hashPassword(password) {
  const salt = randomBytes(16).toString("hex");
  const hash = scryptSync(password, salt, 64).toString("hex");
  return { salt, hash };
}

export function verifyPassword(password, salt, hash) {
  const candidate = scryptSync(password, salt, 64);
  const stored = Buffer.from(hash, "hex");
  return candidate.length === stored.length && timingSafeEqual(candidate, stored);
}

export function parseCookies(header) {
  const out = {};
  if (!header) return out;
  for (const part of header.split(";")) {
    const eq = part.indexOf("=");
    if (eq === -1) continue;
    out[part.slice(0, eq).trim()] = decodeURIComponent(part.slice(eq + 1).trim());
  }
  return out;
}

export function createSession(db, userId) {
  const token = randomBytes(32).toString("hex");
  const now = new Date();
  const expires = new Date(now.getTime() + SESSION_TTL_MS);
  db.prepare(
    "INSERT INTO sessions (token, user_id, created_at, expires_at) VALUES (?, ?, ?, ?)",
  ).run(token, userId, now.toISOString(), expires.toISOString());
  return { token, expires };
}

export function setSessionCookie(res, token, expires) {
  const attrs = [
    `${SESSION_COOKIE}=${token}`,
    "HttpOnly",
    "Path=/",
    "SameSite=Lax",
    `Expires=${expires.toUTCString()}`,
  ];
  if (process.env.NODE_ENV === "production") attrs.push("Secure");
  res.setHeader("Set-Cookie", attrs.join("; "));
}

export function clearSessionCookie(res) {
  res.setHeader(
    "Set-Cookie",
    `${SESSION_COOKIE}=; HttpOnly; Path=/; SameSite=Lax; Expires=Thu, 01 Jan 1970 00:00:00 GMT`,
  );
}

export function toPublicUser(row) {
  return {
    id: row.id,
    email: row.email,
    displayName: row.display_name,
    avatar: row.avatar,
    theme: row.theme ?? "light",
    textSize: row.text_size ?? "medium",
    createdAt: row.created_at,
  };
}

// Reads the session cookie, resolves the user, and either attaches
// req.user or responds 401. Applied to every route except auth itself.
export function requireAuth(db) {
  return (req, res, next) => {
    const cookies = parseCookies(req.headers.cookie);
    const token = cookies[SESSION_COOKIE];
    if (!token) return res.status(401).json({ error: "Not signed in" });

    const session = db
      .prepare("SELECT * FROM sessions WHERE token = ?")
      .get(token);
    if (!session || new Date(session.expires_at) < new Date()) {
      if (session) db.prepare("DELETE FROM sessions WHERE token = ?").run(token);
      clearSessionCookie(res);
      return res.status(401).json({ error: "Session expired" });
    }

    const user = db
      .prepare("SELECT * FROM users WHERE id = ?")
      .get(session.user_id);
    if (!user) {
      clearSessionCookie(res);
      return res.status(401).json({ error: "Not signed in" });
    }

    req.user = user;
    req.sessionToken = token;
    next();
  };
}

export { SESSION_COOKIE };
