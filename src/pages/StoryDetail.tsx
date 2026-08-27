import { useEffect, useMemo, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { api } from "../api";
import type { StoryDetail as StoryDetailData } from "../types";
import ScripturalConcordanceCard from "../components/ScripturalConcordanceCard";
import { getConcordanceForStory } from "../concordance";

export default function StoryDetail() {
  const { storyId } = useParams();
  const [story, setStory] = useState<StoryDetailData | null>(null);
  const [error, setError] = useState(false);

  useEffect(() => {
    if (!storyId) return;
    setStory(null);
    api.story(storyId).then(setStory).catch(() => setError(true));
    window.scrollTo(0, 0);
  }, [storyId]);

  const concordanceThreads = useMemo(
    () => (story ? getConcordanceForStory(story.id) : []),
    [story],
  );

  if (error)
    return (
      <div className="page status status--error enter">Story not found.</div>
    );
  if (!story)
    return (
      <div className="page" role="status" aria-busy="true">
        <span className="sr-only">Loading the story…</span>
        <div aria-hidden="true">
          <div className="skel skel-line" style={{ width: "5rem", height: "0.9rem" }} />
          <div
            className="skel skel-line"
            style={{ width: "40%", height: "0.7rem", marginTop: "1.6rem" }}
          />
          <div
            className="skel skel-line"
            style={{ width: "80%", height: "1.7rem", marginTop: "0.6rem" }}
          />
          <div
            className="skel skel-line"
            style={{ width: "95%", marginTop: "1rem" }}
          />
          <div
            className="skel skel-line"
            style={{ width: "60%", marginTop: "0.5rem" }}
          />
          <div
            className="skel skel-block"
            style={{ height: "2.6rem", width: "10rem", marginTop: "1.4rem" }}
          />
          <div
            style={{
              marginTop: "2.5rem",
              display: "flex",
              flexDirection: "column",
              gap: "0.75rem",
            }}
          >
            {Array.from({ length: 4 }).map((_, i) => (
              <div key={i} className="skel skel-line" style={{ height: "1rem" }} />
            ))}
          </div>
        </div>
      </div>
    );

  const { progress } = story;
  const started = progress.openedChapters > 0;
  const planned = story.contentStatus === "planned";
  const continueChapterId =
    progress.lastReadChapterId ?? story.chapters[0]?.id;

  return (
    <div className="page">
      <nav className="breadcrumb">
        <Link to="/" viewTransition>← Library</Link>
      </nav>

      <header className="story-header enter">
        <div className="story-card-epic">
          {story.epic} · {story.section}
        </div>
        <h1>{story.title}</h1>
        <p className="source-attribution">{story.sourceAttribution}</p>
        <p className="story-desc">{story.description}</p>
        {story.reviewFlag && (
          <p className="review-flag">
            <span className="review-flag-label">A note on this story</span>{" "}
            {story.reviewFlag}
          </p>
        )}
        {continueChapterId && (
          <Link
            className="button-primary"
            to={`/story/${story.id}/chapter/${continueChapterId}`}
            viewTransition
          >
            {started ? "Continue Reading" : "Begin Reading"}
          </Link>
        )}
      </header>

      {planned ? (
        <section className="planned-notice">
          <p>
            This story is catalogued but not yet written. It's part of the
            path ahead. Check back as the library grows.
          </p>
        </section>
      ) : (
        <section>
          <h2 className="section-heading">Chapters</h2>
          <ol className="chapter-list enter-stagger">
            {story.chapters.map((ch) => (
              <li key={ch.id}>
                <Link
                  className="chapter-row"
                  to={`/story/${story.id}/chapter/${ch.id}`}
                  viewTransition
                >
                  <span className="chapter-row-seq">{ch.sequence}</span>
                  <span className="chapter-row-title">{ch.title}</span>
                  <span className="chapter-row-state">
                    {ch.completed ? "✓" : ch.opened ? "· reading" : ""}
                  </span>
                </Link>
              </li>
            ))}
          </ol>
        </section>
      )}

      {story.characters.length > 0 && (
        <section>
          <h2 className="section-heading">Characters in this story</h2>
          <ul className="character-chips">
            {story.characters.map((c) => (
              <li key={c.id}>
                <Link className="chip" to={`/character/${c.id}`} viewTransition>
                  {c.name}
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}

      {concordanceThreads.length > 0 && (
        <section className="concordance-section">
          <h2 className="section-heading">Scriptural Concordance & Cross-References</h2>
          <div className="concordance-list">
            {concordanceThreads.map((thread) => (
              <ScripturalConcordanceCard
                key={thread.id}
                thread={thread}
                currentStoryId={story.id}
              />
            ))}
          </div>
        </section>
      )}
    </div>
  );
}
