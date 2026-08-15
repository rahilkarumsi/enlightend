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

  if (error) return <div className="page status">Chapter not found.</div>;
  if (!chapter) return <div className="page status">Loading…</div>;

  const finishChapter = async () => {
    await api.markCompleted(chapter.id).catch(() => {});
    if (chapter.next) {
      navigate(`/story/${chapter.storyId}/chapter/${chapter.next.id}`);
    } else {
      navigate(`/story/${chapter.storyId}`);
    }
  };

  return (
    <div className="page reader">
      <nav className="breadcrumb">
        <Link to={`/story/${chapter.storyId}`}>← {chapter.story.title}</Link>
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
