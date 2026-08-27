import type {
  Chapter,
  ChatMessage,
  CharacterDetail,
  DharmicReflection,
  FlameStatus,
  Journey,
  QuizAnswer,
  QuizAttemptResult,
  QuizDetail,
  QuizSummary,
  SadhanaPath,
  Story,
  StoryDetail,
  TextSize,
  Theme,
  User,
} from "./types";
import {
  cacheChapter,
  getCachedChapter,
  queueProgress,
  drainProgressQueue,
} from "./offlineStorage";

export class ApiError extends Error {
  status: number;
  constructor(status: number, message: string) {
    super(message);
    this.status = status;
  }
}

async function parseErrorMessage(res: Response): Promise<string> {
  try {
    const body = await res.json();
    if (typeof body?.error === "string") return body.error;
  } catch {
    // fall through to generic message
  }
  return `Request failed: ${res.status}`;
}

async function get<T>(path: string): Promise<T> {
  const res = await fetch(`/api${path}`, { credentials: "include" });
  if (!res.ok) throw new ApiError(res.status, await parseErrorMessage(res));
  return res.json();
}

async function send<T>(
  method: string,
  path: string,
  body?: unknown,
): Promise<T> {
  const res = await fetch(`/api${path}`, {
    method,
    credentials: "include",
    headers: body !== undefined ? { "Content-Type": "application/json" } : undefined,
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  if (!res.ok) throw new ApiError(res.status, await parseErrorMessage(res));
  return res.json();
}

export const api = {
  stories: () => get<Story[]>("/stories"),
  story: (id: string) => get<StoryDetail>(`/stories/${id}`),
  chapter: async (id: string): Promise<Chapter> => {
    try {
      const data = await get<Chapter>(`/chapters/${id}`);
      cacheChapter(data);
      if (data.next?.id) {
        get<Chapter>(`/chapters/${data.next.id}`)
          .then((nextData) => cacheChapter(nextData))
          .catch(() => {});
      }
      return data;
    } catch (err) {
      const cached = getCachedChapter(id);
      if (cached) return cached;
      throw err;
    }
  },
  character: (id: string) => get<CharacterDetail>(`/characters/${id}`),
  journey: () => get<Journey>("/journey"),
  flame: () => get<FlameStatus>("/flame"),
  markOpened: async (chapterId: string) => {
    try {
      const res = await send<{ ok: true }>("POST", "/progress/opened", { chapterId });
      drainProgressQueue((type, id) =>
        send<{ ok: true }>("POST", `/progress/${type}`, { chapterId: id }),
      );
      return res;
    } catch {
      queueProgress("opened", chapterId);
      return { ok: true as const };
    }
  },
  markCompleted: async (chapterId: string) => {
    try {
      const res = await send<{ ok: true }>("POST", "/progress/completed", { chapterId });
      drainProgressQueue((type, id) =>
        send<{ ok: true }>("POST", `/progress/${type}`, { chapterId: id }),
      );
      return res;
    } catch {
      queueProgress("completed", chapterId);
      return { ok: true as const };
    }
  },

  quizzes: () => get<QuizSummary[]>("/quizzes"),
  quiz: (storyId: string) => get<QuizDetail>(`/quizzes/${storyId}`),
  submitQuiz: (storyId: string, answers: QuizAnswer[]) =>
    send<QuizAttemptResult>("POST", `/quizzes/${storyId}/attempt`, { answers }),

  reflections: () => get<DharmicReflection[]>("/reflections"),
  reflection: (chapterId: string) => get<DharmicReflection>(`/reflections/${chapterId}`),
  saveReflection: (chapterId: string, payload: { prompt: string; body: string }) =>
    send<DharmicReflection>("PUT", `/reflections/${chapterId}`, payload),
  deleteReflection: (chapterId: string) =>
    send<{ ok: true }>("DELETE", `/reflections/${chapterId}`),

  sadhanaPaths: () => get<SadhanaPath[]>("/sadhana"),
  sadhanaPath: (id: string) => get<SadhanaPath>(`/sadhana/${id}`),

  me: () => get<{ user: User }>("/auth/me"),
  signup: (email: string, password: string, displayName: string) =>
    send<{ user: User }>("POST", "/auth/signup", { email, password, displayName }),
  login: (email: string, password: string) =>
    send<{ user: User }>("POST", "/auth/login", { email, password }),
  logout: () => send<{ ok: true }>("POST", "/auth/logout"),
  updateProfile: (updates: {
    displayName?: string;
    avatar?: string;
    theme?: Theme;
    textSize?: TextSize;
  }) => send<{ user: User }>("PATCH", "/auth/me", updates),
  changePassword: (currentPassword: string, newPassword: string) =>
    send<{ ok: true }>("POST", "/auth/change-password", {
      currentPassword,
      newPassword,
    }),

  chat: (messages: ChatMessage[]) =>
    send<{ message: ChatMessage }>("POST", "/chat", { messages }),
};
