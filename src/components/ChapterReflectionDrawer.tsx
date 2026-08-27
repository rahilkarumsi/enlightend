import { useEffect, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { api } from "../api";
import type { DharmicReflection } from "../types";

interface Props {
  chapterId: string;
  chapterTitle: string;
  storyTitle: string;
}

const DEFAULT_PROMPTS = [
  "Where in your life do duty (dharma) and personal attachment pull in opposite directions?",
  "What subtle truth does this threshold ask you to surrender, endure, or accept?",
  "How does the spiritual teaching in this chapter illuminate your present path?",
];

export default function ChapterReflectionDrawer({
  chapterId,
  chapterTitle: _chapterTitle,
  storyTitle: _storyTitle,
}: Props) {
  const [_reflection, setReflection] = useState<DharmicReflection | null>(null);
  const [prompt, setPrompt] = useState(DEFAULT_PROMPTS[0]);
  const [body, setBody] = useState("");
  const [saveStatus, setSaveStatus] = useState<"idle" | "saving" | "saved">("idle");
  const [isOpen, setIsOpen] = useState(false);
  const saveTimeoutRef = useRef<number | null>(null);

  // Load existing reflection if one exists
  useEffect(() => {
    setReflection(null);
    setBody("");
    setSaveStatus("idle");
    api
      .reflection(chapterId)
      .then((r) => {
        setReflection(r);
        setPrompt(r.prompt || DEFAULT_PROMPTS[0]);
        setBody(r.body);
        setIsOpen(true);
      })
      .catch(() => {
        // No existing reflection yet
      });
  }, [chapterId]);

  const handleBodyChange = (text: string) => {
    setBody(text);
    setSaveStatus("saving");
    if (saveTimeoutRef.current) clearTimeout(saveTimeoutRef.current);

    saveTimeoutRef.current = window.setTimeout(async () => {
      const trimmed = text.trim();
      if (!trimmed) {
        setSaveStatus("idle");
        return;
      }
      try {
        const saved = await api.saveReflection(chapterId, {
          prompt,
          body: trimmed,
        });
        setReflection(saved);
        setSaveStatus("saved");
      } catch {
        setSaveStatus("idle");
      }
    }, 1200);
  };

  const handlePromptChange = (newPrompt: string) => {
    setPrompt(newPrompt);
    if (body.trim()) {
      api.saveReflection(chapterId, { prompt: newPrompt, body: body.trim() }).catch(() => {});
    }
  };

  return (
    <section className="chapter-reflection-section" aria-label="Personal Dharmic Reflection">
      <div className="chapter-reflection-card">
        <button
          type="button"
          className="chapter-reflection-header"
          onClick={() => setIsOpen((v) => !v)}
          aria-expanded={isOpen}
        >
          <div className="chapter-reflection-title-wrap">
            <span className="chapter-reflection-dot" aria-hidden="true" />
            <div>
              <h3 className="chapter-reflection-title">Personal Dharmic Reflection</h3>
              <p className="chapter-reflection-sub">
                {body.trim()
                  ? "Reflection recorded · tap to view or edit"
                  : "Contemplate and journal how this teaching speaks to your life"}
              </p>
            </div>
          </div>
          <span className="chapter-reflection-toggle-icon">{isOpen ? "−" : "+"}</span>
        </button>

        {isOpen && (
          <div className="chapter-reflection-body enter">
            <div className="chapter-reflection-prompts">
              <span className="chapter-reflection-prompt-label">Contemplative Focus:</span>
              <div className="chapter-reflection-prompt-pills">
                {DEFAULT_PROMPTS.map((p, idx) => (
                  <button
                    key={idx}
                    type="button"
                    className={`chapter-reflection-prompt-pill ${
                      prompt === p ? "chapter-reflection-prompt-pill--active" : ""
                    }`}
                    onClick={() => handlePromptChange(p)}
                  >
                    Focus {idx + 1}
                  </button>
                ))}
              </div>
            </div>

            <blockquote className="chapter-reflection-active-prompt">
              "{prompt}"
            </blockquote>

            <textarea
              className="chapter-reflection-textarea"
              placeholder="Record your thoughts, realizations, or prayer here. Your words are saved quietly to your account…"
              value={body}
              onChange={(e) => handleBodyChange(e.target.value)}
              rows={4}
            />

            <div className="chapter-reflection-footer">
              <div className="chapter-reflection-status">
                {saveStatus === "saving" && <span>Saving reflection…</span>}
                {saveStatus === "saved" && <span className="saved-indicator">✓ Saved to journal</span>}
              </div>
              <Link to="/journal" className="chapter-reflection-journal-link" viewTransition>
                View all reflections →
              </Link>
            </div>
          </div>
        )}
      </div>
    </section>
  );
}
