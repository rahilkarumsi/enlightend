import type { Chapter } from "./types";

const CHAPTER_CACHE_PREFIX = "enlightend_chapter_";
const PENDING_SYNC_KEY = "enlightend_pending_sync_v1";

interface PendingAction {
  type: "opened" | "completed";
  chapterId: string;
  timestamp: number;
}

export function cacheChapter(chapter: Chapter): void {
  try {
    localStorage.setItem(
      `${CHAPTER_CACHE_PREFIX}${chapter.id}`,
      JSON.stringify(chapter),
    );
  } catch {
    // Quota exceeded or storage unavailable — graceful fallback
  }
}

export function getCachedChapter(id: string): Chapter | null {
  try {
    const raw = localStorage.getItem(`${CHAPTER_CACHE_PREFIX}${id}`);
    if (!raw) return null;
    return JSON.parse(raw) as Chapter;
  } catch {
    return null;
  }
}

export function queueProgress(
  type: "opened" | "completed",
  chapterId: string,
): void {
  try {
    const raw = localStorage.getItem(PENDING_SYNC_KEY);
    const list: PendingAction[] = raw ? JSON.parse(raw) : [];
    // Deduplicate same action for same chapter
    if (!list.some((a) => a.type === type && a.chapterId === chapterId)) {
      list.push({ type, chapterId, timestamp: Date.now() });
      localStorage.setItem(PENDING_SYNC_KEY, JSON.stringify(list));
    }
  } catch {
    // Storage unavailable
  }
}

export async function drainProgressQueue(
  sendFn: (type: "opened" | "completed", chapterId: string) => Promise<unknown>,
): Promise<void> {
  try {
    const raw = localStorage.getItem(PENDING_SYNC_KEY);
    if (!raw) return;
    const list: PendingAction[] = JSON.parse(raw);
    if (!Array.isArray(list) || list.length === 0) return;

    const remaining: PendingAction[] = [];
    for (const action of list) {
      try {
        await sendFn(action.type, action.chapterId);
      } catch {
        remaining.push(action);
      }
    }

    if (remaining.length > 0) {
      localStorage.setItem(PENDING_SYNC_KEY, JSON.stringify(remaining));
    } else {
      localStorage.removeItem(PENDING_SYNC_KEY);
    }
  } catch {
    // Ignore drainage failure
  }
}

export function isOnline(): boolean {
  return typeof navigator !== "undefined" ? navigator.onLine : true;
}

export function onConnectivityChange(
  callback: (online: boolean) => void,
): () => void {
  if (typeof window === "undefined") return () => {};

  const handleOnline = () => callback(true);
  const handleOffline = () => callback(false);

  window.addEventListener("online", handleOnline);
  window.addEventListener("offline", handleOffline);

  return () => {
    window.removeEventListener("online", handleOnline);
    window.removeEventListener("offline", handleOffline);
  };
}
