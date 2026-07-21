import type {
  Chapter,
  CharacterDetail,
  Journey,
  Story,
  StoryDetail,
} from "./types";

async function get<T>(path: string): Promise<T> {
  const res = await fetch(`/api${path}`);
  if (!res.ok) throw new Error(`Request failed: ${res.status}`);
  return res.json();
}

async function post(path: string, body: unknown): Promise<void> {
  const res = await fetch(`/api${path}`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  if (!res.ok) throw new Error(`Request failed: ${res.status}`);
}

export const api = {
  stories: () => get<Story[]>("/stories"),
  story: (id: string) => get<StoryDetail>(`/stories/${id}`),
  chapter: (id: string) => get<Chapter>(`/chapters/${id}`),
  character: (id: string) => get<CharacterDetail>(`/characters/${id}`),
  journey: () => get<Journey>("/journey"),
  markOpened: (chapterId: string) => post("/progress/opened", { chapterId }),
  markCompleted: (chapterId: string) =>
    post("/progress/completed", { chapterId }),
};
