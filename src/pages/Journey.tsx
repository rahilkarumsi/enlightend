import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { api } from "../api";
import type { Journey as JourneyData, JourneyStory } from "../types";
import { markStoryTransition } from "../storyTransition";
import EngagementFlame from "../components/EngagementFlame";

function storyLink(story: JourneyStory) {
  // In-progress stories resume where the reader left off; others open the
  // story's table of contents.
  if (story.state === "in_progress" && story.lastReadChapterId) {
    return `/story/${story.id}/chapter/${story.lastReadChapterId}`;
  }
  return `/story/${story.id}`;
}

const STATE_LABEL: Record<JourneyStory["state"], string> = {
  planned: "Coming soon",
  unread: "Not yet begun",
  in_progress: "On the path",
  completed: "Journeyed through",
};

export default function Journey() {
  const [journey, setJourney] = useState<JourneyData | null>(null);
  const [error, setError] = useState(false);
  const [flameIntensity, setFlameIntensity] = useState(0);

  useEffect(() => {
    api.journey().then(setJourney).catch(() => setError(true));
    api
      .flame()
      .then((f) => setFlameIntensity(f.intensity))
      .catch(() => {});
  }, []);

  if (error)
    return (
      <div className="page status status--error enter">
        Could not reach the library.
      </div>
    );
  if (!journey)
    return (
      <div className="page" role="status" aria-busy="true">
        <span className="sr-only">Loading your journey…</span>
        <div aria-hidden="true">
          <div style={{ textAlign: "center", padding: "2rem 0 1.5rem" }}>
            <div className="skel skel-title" style={{ width: "10rem" }} />
          </div>
          <div
            style={{
              display: "flex",
              justifyContent: "center",
              gap: "1rem",
              padding: "1.2rem 0",
              borderTop: "1px solid var(--hairline)",
              borderBottom: "1px solid var(--hairline)",
            }}
          >
            {Array.from({ length: 3 }).map((_, i) => (
              <div
                key={i}
                className="skel skel-line"
                style={{ width: "5rem", height: "2rem" }}
              />
            ))}
          </div>
          <div
            className="journey-grid"
            style={{ marginTop: "2.2rem" }}
          >
            {Array.from({ length: 6 }).map((_, i) => (
              <div key={i} className="skel skel-block" style={{ height: "4.4rem" }} />
            ))}
          </div>
        </div>
      </div>
    );

  const { summary } = journey;
  const hasBegun = summary.storiesCompleted + summary.storiesInProgress > 0;

  return (
    <div className="page">
      <header className="journey-header enter">
        <div className="journey-flame" aria-hidden="true">
          <EngagementFlame size={44} intensity={flameIntensity} />
        </div>
        <h1>My Journey</h1>
        <p className="app-subtitle">Your path through the tradition so far</p>
      </header>

      <section className="journey-summary enter">
        <div className="journey-stat">
          <div className="journey-stat-value">{summary.storiesCompleted}</div>
          <div className="journey-stat-label">
            {summary.storiesCompleted === 1
              ? "story journeyed through"
              : "stories journeyed through"}
          </div>
        </div>
        <div className="journey-stat">
          <div className="journey-stat-value">{summary.storiesInProgress}</div>
          <div className="journey-stat-label">
            {summary.storiesInProgress === 1
              ? "story on the path"
              : "stories on the path"}
          </div>
        </div>
        <div className="journey-stat">
          <div className="journey-stat-value">{summary.chaptersRead}</div>
          <div className="journey-stat-label">
            {summary.chaptersRead === 1 ? "chapter read" : "chapters read"}
          </div>
        </div>
      </section>

      {summary.daysThisMonth > 0 && (
        <p className="journey-return">
          You've returned to this path{" "}
          {summary.daysThisMonth === 1
            ? "once"
            : `on ${summary.daysThisMonth} days`}{" "}
          this month.
        </p>
      )}

      {!hasBegun && (
        <p className="journey-return">
          Every journey begins with a single chapter.{" "}
          <Link to="/" className="char-link" viewTransition>
            Choose a story to begin.
          </Link>
        </p>
      )}

      {journey.epics.map((epic) => (
        <section key={epic.epic} className="journey-epic">
          <h2 className="journey-epic-title">{epic.epic}</h2>
          {epic.sections.map((section) => (
            <div key={section.section} className="journey-section">
              {section.section && (
                <h3 className="journey-section-title">{section.section}</h3>
              )}
              <ul className="journey-grid enter-stagger">
                {section.stories.map((story) => (
                  <li key={story.id}>
                    <Link
                      className={`journey-story journey-story--${story.state}`}
                      to={storyLink(story)}
                      viewTransition
                      onClick={markStoryTransition}
                    >
                      <span
                        className="journey-story-mark"
                        aria-hidden="true"
                      />
                      <span className="journey-story-title">
                        {story.title}
                      </span>
                      <span className="journey-story-state">
                        {story.state === "in_progress"
                          ? `${STATE_LABEL.in_progress} · chapter ${story.completedChapters + 1} of ${story.totalChapters}`
                          : STATE_LABEL[story.state]}
                      </span>
                    </Link>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </section>
      ))}
    </div>
  );
}
