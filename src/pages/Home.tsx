import { useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import { api } from "../api";
import type { Story } from "../types";
import { epicSlug } from "../epicSlug";
import { markStoryTransition } from "../storyTransition";
import { getTodayFestival } from "../festivalCalendar";

// Same brief, evocative line used on the signed-out Landing page, kept
// in sync deliberately so a reader sees one consistent voice describing
// each collection whether they're signed in or not.
const EPIC_NOTES: Record<string, string> = {
  Ramayana: "The exile, the war for Sita, the return",
  Mahabharata: "The war that ends an age",
  Krishna: "From Vrindavan to the Gita",
  Shiva: "The ascetic and the household god",
  Devi: "The goddess in her many forms",
  "Sages & Devotees": "The keepers of the tradition",
};

interface CollectionSummary {
  epic: string;
  total: number;
  written: number;
  completed: number;
}

// The API already returns stories in the app's fixed epic order, so a
// Map preserving insertion order is enough to keep collections in that
// same order here, with no separate sort needed.
function summarize(stories: Story[]): CollectionSummary[] {
  const byEpic = new Map<string, CollectionSummary>();
  for (const story of stories) {
    const entry = byEpic.get(story.epic) ?? {
      epic: story.epic,
      total: 0,
      written: 0,
      completed: 0,
    };
    entry.total += 1;
    if (story.contentStatus !== "planned") entry.written += 1;
    const { totalChapters, completedChapters } = story.progress;
    if (totalChapters > 0 && completedChapters >= totalChapters) entry.completed += 1;
    byEpic.set(story.epic, entry);
  }
  return [...byEpic.values()];
}

// The flat list used to make an in-progress story visible just by
// scrolling past it. Collapsing 503 stories into six collections loses
// that at-a-glance resume point, so this restores it as a single,
// explicit shortcut instead.
function findContinueReading(stories: Story[]): Story | undefined {
  return stories.find((s) => {
    const { openedChapters, completedChapters, totalChapters } = s.progress;
    const finished = totalChapters > 0 && completedChapters >= totalChapters;
    return openedChapters > 0 && !finished;
  });
}

export default function Home() {
  const [stories, setStories] = useState<Story[] | null>(null);
  const [error, setError] = useState(false);

  useEffect(() => {
    api.stories().then(setStories).catch(() => setError(true));
  }, []);

  const collections = useMemo(() => (stories ? summarize(stories) : []), [stories]);
  const continueReading = useMemo(
    () => (stories ? findContinueReading(stories) : undefined),
    [stories],
  );

  const todaysFestival = useMemo(() => {
    const fest = getTodayFestival();
    if (!fest || !stories) return null;
    const story = stories.find((s) => s.id === fest.storyId);
    if (!story || story.contentStatus === "planned") return null;
    return { ...fest, story };
  }, [stories]);

  if (error)
    return (
      <div className="page status status--error enter">
        Could not reach the library.
      </div>
    );
  if (!stories)
    return (
      <div className="page" role="status" aria-busy="true">
        <span className="sr-only">Loading the library…</span>
        <header className="home-header" aria-hidden="true">
          <div className="skel skel-title" />
          <div
            className="skel skel-line"
            style={{ width: "70%", margin: "0.7rem auto 0" }}
          />
        </header>
        <div className="collection-list" style={{ marginTop: "0.5rem" }} aria-hidden="true">
          {Array.from({ length: 6 }).map((_, i) => (
            <div key={i} className="skel skel-block" style={{ height: "5.4rem" }} />
          ))}
        </div>
      </div>
    );

  return (
    <div className="page">
      <header className="home-header enter">
        <h1 className="app-title">enlightend</h1>
        <p className="app-subtitle">
          Hindu sacred stories, told in full. Itihasa and Puranic narrative,
          read the way scripture deserves to be read.
        </p>
      </header>

      {continueReading && (
        <Link
          className="continue-card enter"
          to={
            continueReading.progress.lastReadChapterId
              ? `/story/${continueReading.id}/chapter/${continueReading.progress.lastReadChapterId}`
              : `/story/${continueReading.id}`
          }
          viewTransition
          onClick={markStoryTransition}
        >
          <span className="continue-card-label">Continue reading</span>
          <span className="continue-card-title">{continueReading.title}</span>
          <span className="continue-card-progress">
            {continueReading.progress.completedChapters} of{" "}
            {continueReading.progress.totalChapters} chapters
          </span>
        </Link>
      )}

      {todaysFestival && (
        <Link
          className="festival-banner enter"
          to={`/story/${todaysFestival.storyId}`}
          viewTransition
          onClick={markStoryTransition}
        >
          <div className="festival-banner-kicker">
            <span className="festival-banner-dot" aria-hidden="true" />
            <span>{todaysFestival.title.toUpperCase()}</span>
          </div>
          <p className="festival-banner-blurb">{todaysFestival.blurb}</p>
        </Link>
      )}

      <Link
        className="sadhana-home-banner enter"
        to="/sadhana"
        viewTransition
      >
        <div className="sadhana-home-banner-left">
          <span className="sadhana-home-banner-flame" aria-hidden="true">🪔</span>
          <div>
            <span className="sadhana-home-banner-kicker">7-Day Contemplative Sadhana</span>
            <span className="sadhana-home-banner-title">Guided Reading Paths Across the Epics</span>
          </div>
        </div>
        <span className="sadhana-home-banner-arrow" aria-hidden="true">Explore Paths →</span>
      </Link>

      <ul className="collection-list enter-stagger">
        {collections.map((c) => (
          <li key={c.epic}>
            <Link
              className="collection-card"
              to={`/library/${epicSlug(c.epic)}`}
              viewTransition
            >
              <div className="collection-card-main">
                <h2 className="collection-card-title">{c.epic}</h2>
                <p className="collection-card-note">{EPIC_NOTES[c.epic] ?? ""}</p>
              </div>
              <div className="collection-card-stats">
                <span className="collection-card-count">
                  {c.written} of {c.total} written
                </span>
                {c.completed > 0 && (
                  <span className="collection-card-completed">
                    {c.completed} completed
                  </span>
                )}
              </div>
            </Link>
          </li>
        ))}
      </ul>

      <footer className="home-footer">
        <p>
          These retellings are a first draft awaiting review for accuracy and
          faithfulness. Stories marked "Coming soon" are catalogued but not
          yet written.
        </p>
      </footer>
    </div>
  );
}
