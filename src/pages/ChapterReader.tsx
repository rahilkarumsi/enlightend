import { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { api } from "../api";
import LinkedText from "../components/LinkedText";
import type { Chapter } from "../types";

export default function ChapterReader() {
  const { chapterId } = useParams();
  const navigate = useNavigate();
  const [chapter, setChapter] = useState<Chapter | null>(null);
  const [error, setError] = useState(false);

  useEffect(() => {
    if (!chapterId) return;
    setChapter(null);
    api
      .chapter(chapterId)
      .then((ch) => {
        setChapter(ch);
        window.scrollTo(0, 0);
        // Opening a chapter records progress and the story's last-read position.
        api.markOpened(ch.id).catch(() => {});
      })
      .catch(() => setError(true));
  }, [chapterId]);

  if (error)
    return (
      <div className="page status status--error">Chapter not found.</div>
    );
  if (!chapter)
    return (
      <div className="page reader" role="status" aria-busy="true">
        <span className="sr-only">Loading the chapter…</span>
        <div aria-hidden="true">
          <div className="skel skel-line" style={{ width: "9rem", height: "0.8rem" }} />
          <div
            className="skel skel-line"
            style={{ width: "35%", height: "0.7rem", marginTop: "1.4rem" }}
          />
          <div
            className="skel skel-line"
            style={{ width: "70%", height: "1.6rem", marginTop: "0.6rem" }}
          />
          <div
            style={{
              marginTop: "2rem",
              display: "flex",
              flexDirection: "column",
              gap: "0.6rem",
            }}
          >
            {Array.from({ length: 6 }).map((_, i) => (
              <div
                key={i}
                className="skel skel-line"
                style={{ width: i % 3 === 2 ? "70%" : "100%" }}
              />
            ))}
          </div>
        </div>
      </div>
    );

  const finishChapter = async () => {
    await api.markCompleted(chapter.id).catch(() => {});
    if (chapter.next) {
      navigate(`/story/${chapter.storyId}/chapter/${chapter.next.id}`, {
        viewTransition: true,
      });
    } else {
      navigate(`/story/${chapter.storyId}`, { viewTransition: true });
    }
  };

  return (
    <div className="page reader">
      <nav className="breadcrumb">
        <Link to={`/story/${chapter.storyId}`} viewTransition>
          ← {chapter.story.title}
        </Link>
      </nav>

      <header className="reader-header">
        <div className="reader-kicker">
          Chapter {chapter.sequence} · {chapter.story.sourceAttribution}
        </div>
        <h1>{chapter.title}</h1>
      </header>

      {chapter.recap && (
        <p className="recap">
          <span className="recap-label">Previously</span> {chapter.recap}
        </p>
      )}

      <LinkedText
        className="narrative"
        text={chapter.body}
        characters={chapter.characters}
      />

      <aside className="significance">
        <h2 className="significance-heading">Significance</h2>
        <LinkedText
          className="significance-body"
          text={chapter.significance}
          characters={chapter.characters}
        />
      </aside>

      <nav className="reader-nav">
        {chapter.prev ? (
          <Link
            className="button-secondary"
            to={`/story/${chapter.storyId}/chapter/${chapter.prev.id}`}
            viewTransition
          >
            ← {chapter.prev.title}
          </Link>
        ) : (
          <span />
        )}
        <button className="button-primary" onClick={finishChapter}>
          {chapter.next ? `Next: ${chapter.next.title} →` : "Finish story ✓"}
        </button>
      </nav>
    </div>
  );
}
