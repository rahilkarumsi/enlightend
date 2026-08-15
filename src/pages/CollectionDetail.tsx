import { useEffect, useMemo, useState } from "react";
import { Link, Navigate, useParams } from "react-router-dom";
import { api } from "../api";
import type { Story } from "../types";
import { epicSlug } from "../epicSlug";
import { markStoryTransition } from "../storyTransition";

// Groups one collection's already-ordered stories into sections
// (kanda/parva), preserving the API's order without re-sorting — the
// same grouping the old single-scroll Library page used per epic,
// scoped here to just one epic at a time.
function groupBySection(stories: Story[]) {
  const groups: { section: string; stories: Story[] }[] = [];
  for (const story of stories) {
    const last = groups.at(-1);
    if (last && last.section === story.section) last.stories.push(story);
    else groups.push({ section: story.section, stories: [story] });
  }
  return groups;
}

export default function CollectionDetail() {
  const { epicSlug: slug } = useParams<{ epicSlug: string }>();
  const [stories, setStories] = useState<Story[] | null>(null);
  const [error, setError] = useState(false);

  useEffect(() => {
    api.stories().then(setStories).catch(() => setError(true));
  }, []);

  const epicStories = useMemo(
    () => stories?.filter((s) => epicSlug(s.epic) === slug) ?? null,
    [stories, slug],
  );
  const sections = useMemo(
    () => (epicStories ? groupBySection(epicStories) : []),
    [epicStories],
  );

  if (error)
    return (
      <div className="page status status--error enter">
        Could not reach the library.
      </div>
    );
  if (!stories)
    return (
      <div className="page" role="status" aria-busy="true">
        <span className="sr-only">Loading the collection…</span>
        <header className="collection-header" aria-hidden="true">
          <div className="skel skel-title" />
          <div
            className="skel skel-line"
            style={{ width: "50%", margin: "0.7rem auto 0" }}
          />
        </header>
        <div className="story-list" style={{ marginTop: "1.5rem" }} aria-hidden="true">
          {Array.from({ length: 4 }).map((_, i) => (
            <div key={i} className="skel skel-block" style={{ height: "5.4rem" }} />
          ))}
        </div>
      </div>
    );

  // An unknown or stale slug (or simply no stories in this collection)
  // sends the reader back to the hub rather than showing a dead end.
  if (!epicStories || epicStories.length === 0) {
    return <Navigate to="/" replace />;
  }

  const epicName = epicStories[0].epic;
  const written = epicStories.filter((s) => s.contentStatus !== "planned").length;

  return (
    <div className="page">
      <nav className="breadcrumb">
        <Link to="/" viewTransition>
          ← Library
        </Link>
      </nav>

      <header className="collection-header enter">
        <h1>{epicName}</h1>
        <p className="app-subtitle">
          {written} of {epicStories.length} stories written
        </p>
      </header>

      {sections.map((group, i) => (
        <section key={group.section || i} className="epic-group">
          {group.section && <h2 className="epic-group-title">{group.section}</h2>}
          <ol className="story-list enter-stagger">
            {group.stories.map((story) => {
              const { totalChapters, completedChapters, openedChapters } =
                story.progress;
              const started = openedChapters > 0;
              const finished =
                totalChapters > 0 && completedChapters >= totalChapters;
              const planned = story.contentStatus === "planned";
              return (
                <li key={story.id}>
                  <Link
                    className={
                      "story-card" + (planned ? " story-card--planned" : "")
                    }
                    to={`/story/${story.id}`}
                    viewTransition
                    onClick={markStoryTransition}
                  >
                    <div className="story-card-seq">{story.sequence}</div>
                    <div className="story-card-main">
                      <div className="story-card-epic">{story.section}</div>
                      <h2 className="story-card-title">{story.title}</h2>
                      <p className="story-card-desc">{story.description}</p>
                      {planned ? (
                        <span className="planned-pill">Coming soon</span>
                      ) : (
                        started && (
                          <div className="story-card-progress">
                            <div className="progress-track">
                              <div
                                className="progress-fill"
                                style={{
                                  width: `${(completedChapters / totalChapters) * 100}%`,
                                }}
                              />
                            </div>
                            <span className="progress-label">
                              {finished
                                ? "Completed"
                                : `${completedChapters} of ${totalChapters} chapters`}
                            </span>
                          </div>
                        )
                      )}
                    </div>
                  </Link>
                </li>
              );
            })}
          </ol>
        </section>
      ))}
    </div>
  );
}
