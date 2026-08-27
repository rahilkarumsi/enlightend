export type Theme = "light" | "dark";
export type TextSize = "small" | "medium" | "large";

export interface User {
  id: string;
  email: string;
  displayName: string;
  avatar: string;
  theme: Theme;
  textSize: TextSize;
  createdAt: string;
}

export interface FlameStatus {
  intensity: number;
}

export interface StoryProgress {
  totalChapters: number;
  openedChapters: number;
  completedChapters: number;
  lastReadChapterId: string | null;
}

export type ContentStatus = "planned" | "generated" | "reviewed";

export interface Story {
  id: string;
  title: string;
  epic: string;
  section: string;
  sourceAttribution: string;
  sequence: number;
  description: string;
  contentStatus: ContentStatus;
  reviewFlag: string | null;
  progress: StoryProgress;
}

export type JourneyState = "planned" | "unread" | "in_progress" | "completed";

export interface JourneyStory {
  id: string;
  title: string;
  sequence: number;
  totalChapters: number;
  completedChapters: number;
  state: JourneyState;
  lastReadChapterId: string | null;
}

export interface JourneySection {
  section: string;
  stories: JourneyStory[];
}

export interface JourneyEpic {
  epic: string;
  sections: JourneySection[];
}

export interface Journey {
  summary: {
    storiesCompleted: number;
    storiesInProgress: number;
    chaptersRead: number;
    daysThisMonth: number;
  };
  epics: JourneyEpic[];
}

export interface ChapterListItem {
  id: string;
  title: string;
  sequence: number;
  opened: boolean;
  completed: boolean;
}

export interface CharacterRelation {
  id: string;
  as: string;
  kind: "family" | "devotion" | "bond" | "rivalry" | "divine";
}

export interface Character {
  id: string;
  name: string;
  aliases: string[];
  role: string;
  dharma: string;
  bio: string;
  relations?: CharacterRelation[];
  relatedCharacterIds?: string[];
}

export interface StoryDetail extends Story {
  chapters: ChapterListItem[];
  characters: Character[];
}

export interface CharacterRef {
  id: string;
  name: string;
  aliases: string[];
}

export interface Chapter {
  id: string;
  storyId: string;
  title: string;
  sequence: number;
  recap: string | null;
  body: string;
  significance: string;
  story: Omit<Story, "progress">;
  prev: { id: string; title: string } | null;
  next: { id: string; title: string } | null;
  characters: CharacterRef[];
}

export interface RelatedCharacter extends Character {
  as?: string;
  kind?: "family" | "devotion" | "bond" | "rivalry" | "divine";
}

export interface CharacterDetail extends Character {
  stories: Omit<Story, "progress">[];
  relatedCharacters: RelatedCharacter[];
}

export interface DharmicReflection {
  id: string;
  chapterId: string;
  storyId: string;
  prompt: string;
  body: string;
  createdAt: string;
  updatedAt: string;
  chapterTitle?: string;
  chapterSequence?: number;
  storyTitle?: string;
  epic?: string;
}

export interface QuizSummary {
  storyId: string;
  title: string;
  epic: string;
  section: string;
  sequence: number;
  questionCount: number;
  attemptsCount: number;
  bestScore: number | null;
  bestTotal: number | null;
  lastAttemptAt: string | null;
}

export interface QuizQuestion {
  id: string;
  sequence: number;
  prompt: string;
  choices: string[];
  correctIndex: number;
  explanation: string;
}

export interface QuizDetail {
  storyId: string;
  title: string;
  epic: string;
  section: string;
  sourceAttribution: string;
  reviewFlag: string | null;
  questions: QuizQuestion[];
  attemptsCount: number;
  bestScore: number | null;
  bestTotal: number | null;
}

export interface QuizAnswer {
  questionId: string;
  choiceIndex: number;
}

export interface QuizAttemptResult {
  score: number;
  total: number;
}

export interface ChatMessage {
  role: "user" | "assistant";
  content: string;
}

export interface SadhanaDay {
  day: number;
  title: string;
  contemplationFocus: string;
  chapterId: string;
  storyId: string;
  storyTitle: string;
  epic: string;
  isCompleted?: boolean;
}

export interface SadhanaPath {
  id: string;
  title: string;
  subtitle: string;
  description: string;
  theme: string;
  mandalaSymbol: string;
  durationDays: number;
  completedDays: number;
  isCompleted: boolean;
  currentDay: number;
  days: SadhanaDay[];
}
