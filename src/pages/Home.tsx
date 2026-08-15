import { useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import { api } from "../api";
import type { Story } from "../types";

// Groups the flat, already-ordered story list into epics for display,
// preserving the API's order (Ramayana first, etc.) without re-sorting.
function groupByEpic(stories: Story[]) {
  const groups: { epic: string; stories: Story[] }[] = [];
  for (const story of stories) {
    const last = groups.at(-1);
    if (last && last.epic === story.epic) last.stories.push(story);
    else groups.push({ epic: story.epic, stories: [story] });
  }
  return groups;
}

export default function Home() {
  const [stories, setStories] = useState<Story[] | null>(null);
  const [error, setError] = useState(false);

  useEffect(() => {
    api.stories().then(setStories).catch(() => setError(true));
  }, []);

  const groups = useMemo(() => (stories ? groupByEpic(stories) : []), [stories]);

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
        <div className="story-list" style={{ marginTop: "0.5rem" }} aria-hidden="true">
          {Array.from({ length: 4 }).map((_, i) => (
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
          Hindu sacred stories, told in full — itihasa and Puranic narrative,
          read the way scripture deserves to be read
        </p>
      </header>

      {groups.map((group) => (
        <section key={group.epic} className="epic-group">
          <h2 className="epic-group-title">{group.epic}</h2>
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
