import type {
  Chapter,
  ChatMessage,
  CharacterDetail,
  FlameStatus,
  Journey,
  QuizAnswer,
  QuizAttemptResult,
  QuizDetail,
  QuizSummary,
  Story,
  StoryDetail,
  TextSize,
  Theme,
  User,
} from "./types";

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
  chapter: (id: string) => get<Chapter>(`/chapters/${id}`),
  character: (id: string) => get<CharacterDetail>(`/characters/${id}`),
  journey: () => get<Journey>("/journey"),
  flame: () => get<FlameStatus>("/flame"),
  markOpened: (chapterId: string) =>
    send<{ ok: true }>("POST", "/progress/opened", { chapterId }),
  markCompleted: (chapterId: string) =>
    send<{ ok: true }>("POST", "/progress/completed", { chapterId }),

  quizzes: () => get<QuizSummary[]>("/quizzes"),
  quiz: (storyId: string) => get<QuizDetail>(`/quizzes/${storyId}`),
  submitQuiz: (storyId: string, answers: QuizAnswer[]) =>
    send<QuizAttemptResult>("POST", `/quizzes/${storyId}/attempt`, { answers }),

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
