import { useEffect, useMemo, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { api } from "../api";
import { useAuth } from "../auth";
import LinkedText from "../components/LinkedText";
import AudioCompanion from "../components/AudioCompanion";
import ChapterReflectionDrawer from "../components/ChapterReflectionDrawer";
import SacredShlokaCard from "../components/SacredShlokaCard";
import type { Chapter, TextSize } from "../types";
import { speakSanskrit, type GlossaryEntry } from "../glossary";
import { getShlokaForChapter } from "../shlokas";
import { isOnline, onConnectivityChange } from "../offlineStorage";

const TEXT_SIZES: TextSize[] = ["small", "medium", "large"];

export default function ChapterReader() {
  const { chapterId } = useParams();
  const navigate = useNavigate();
  const { user, updateProfile } = useAuth();
  const [chapter, setChapter] = useState<Chapter | null>(null);
  const [error, setError] = useState(false);
  const [showAudio, setShowAudio] = useState(false);
  const [activeParagraph, setActiveParagraph] = useState(0);
  const [selectedGlossary, setSelectedGlossary] = useState<GlossaryEntry | null>(null);
  const [online, setOnline] = useState(isOnline());

  useEffect(() => {
    return onConnectivityChange((status) => setOnline(status));
  }, []);
  // Local, optimistic copy of the account's textSize: switching size
  // should feel instant while mid-chapter, not wait on a round trip.
  // Seeded once from the account and kept in sync if it changes
  // elsewhere (e.g. Profile), then persisted in the background here.
  const [textSize, setTextSize] = useState<TextSize>(user?.textSize ?? "medium");

  const audioParagraphs = useMemo(() => {
    if (!chapter) return [];
    const list = [`Chapter ${chapter.sequence}: ${chapter.title}.`];
    if (chapter.recap) list.push(`Previously: ${chapter.recap}`);
    const bodyParas = chapter.body.split(/\n{2,}/).map((p) => p.trim()).filter(Boolean);
    list.push(...bodyParas);
    if (chapter.significance) list.push(`Significance: ${chapter.significance.trim()}`);
    return list;
  }, [chapter]);

  const shloka = useMemo(() => (chapter ? getShlokaForChapter(chapter.id) : undefined), [chapter]);

  useEffect(() => {
    if (user?.textSize) setTextSize(user.textSize);
  }, [user?.textSize]);

  const pickTextSize = (size: TextSize) => {
    if (size === textSize) return;
    setTextSize(size);
    updateProfile({ textSize: size }).catch(() => {
      // Reading is more important than the sync succeeding — leave the
      // local choice in place and just let the next save retry it.
    });
  };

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
    <div className="page reader" data-text-size={textSize}>
      <div className="reader-top">
        <nav className="breadcrumb">
          <Link to={`/story/${chapter.storyId}`} viewTransition>
            ← {chapter.story.title}
          </Link>
          {!online && (
            <span className="reader-offline-badge" title="Reading offline from local cache">
              <span className="reader-offline-dot" aria-hidden="true" />
              Offline
            </span>
          )}
        </nav>

        <div className="reader-actions">
          <button
            type="button"
            className={`reader-audio-btn ${showAudio ? "reader-audio-btn--active" : ""}`}
            onClick={() => setShowAudio((v) => !v)}
            aria-label="Toggle sacred audio companion"
            title="Sacred audio companion"
          >
            {showAudio ? "🔊" : "🎧"}
          </button>

          <div className="text-size-picker" role="group" aria-label="Text size">
            {TEXT_SIZES.map((size) => (
              <button
                key={size}
                type="button"
                className={
                  "text-size-option" + (textSize === size ? " text-size-option--active" : "")
                }
                onClick={() => pickTextSize(size)}
                aria-pressed={textSize === size}
                aria-label={`${size} text`}
              >
                A
              </button>
            ))}
          </div>
        </div>
      </div>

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
        onSelectGlossary={setSelectedGlossary}
      />

      {shloka && <SacredShlokaCard shloka={shloka} />}

      <aside className="significance">
        <h2 className="significance-heading">Significance</h2>
        <LinkedText
          className="significance-body"
          text={chapter.significance}
          characters={chapter.characters}
          onSelectGlossary={setSelectedGlossary}
        />
      </aside>

      <ChapterReflectionDrawer
        chapterId={chapter.id}
        chapterTitle={chapter.title}
        storyTitle={chapter.story.title}
      />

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

      {selectedGlossary && (
        <aside className="glossary-popover enter" role="dialog" aria-label="Dharmic Concept">
          <div className="glossary-popover-header">
            <div className="glossary-popover-meta">
              <div className="glossary-popover-kind-row">
                <span className="glossary-popover-kind">
                  {selectedGlossary.category.toUpperCase()}
                </span>
                {selectedGlossary.phonetic && (
                  <span className="glossary-popover-phonetic">
                    [{selectedGlossary.phonetic}]
                  </span>
                )}
              </div>
              <div className="glossary-popover-title-row">
                <h3 className="glossary-popover-term">
                  {selectedGlossary.term} ·{" "}
                  <span className="glossary-popover-sanskrit">{selectedGlossary.sanskrit}</span>
                </h3>
                <button
                  type="button"
                  className="glossary-audio-btn"
                  onClick={() => speakSanskrit(selectedGlossary.term, selectedGlossary.sanskrit)}
                  aria-label={`Listen to pronunciation of ${selectedGlossary.term}`}
                  title="Listen to authentic pronunciation"
                >
                  🔊
                </button>
              </div>
            </div>
            <button
              type="button"
              className="glossary-popover-close"
              onClick={() => setSelectedGlossary(null)}
              aria-label="Close definition"
            >
              ✕
            </button>
          </div>
          <p className="glossary-popover-def">{selectedGlossary.definition}</p>
          <div className="glossary-popover-sig">
            <span className="glossary-popover-sig-label">Dharmic Significance</span>
            <p className="glossary-popover-sig-text">{selectedGlossary.dharmicSignificance}</p>
          </div>
        </aside>
      )}

      {showAudio && (
        <AudioCompanion
          chapterTitle={chapter.title}
          storyTitle={chapter.story.title}
          epic={chapter.story.epic}
          paragraphs={audioParagraphs}
          currentParagraph={activeParagraph}
          onParagraphChange={setActiveParagraph}
          onClose={() => setShowAudio(false)}
        />
      )}
    </div>
  );
}
