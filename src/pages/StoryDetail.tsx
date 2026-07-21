import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { api } from "../api";
import type { StoryDetail as StoryDetailData } from "../types";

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

  if (error) return <div className="page status">Story not found.</div>;
  if (!story) return <div className="page status">Loading…</div>;

  const { progress } = story;
  const started = progress.openedChapters > 0;
  const planned = story.contentStatus === "planned";
  const continueChapterId =
    progress.lastReadChapterId ?? story.chapters[0]?.id;

  return (
    <div className="page">
      <nav className="breadcrumb">
        <Link to="/">← Library</Link>
      </nav>

      <header className="story-header">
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
          >
            {started ? "Continue Reading" : "Begin Reading"}
          </Link>
        )}
      </header>

      {planned ? (
        <section className="planned-notice">
          <p>
            This story is catalogued but not yet written. It's part of the
            path ahead — check back as the library grows.
          </p>
        </section>
      ) : (
        <section>
          <h2 className="section-heading">Chapters</h2>
          <ol className="chapter-list">
            {story.chapters.map((ch) => (
              <li key={ch.id}>
                <Link
                  className="chapter-row"
                  to={`/story/${story.id}/chapter/${ch.id}`}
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
                <Link className="chip" to={`/character/${c.id}`}>
                  {c.name}
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}
    </div>
  );
}
