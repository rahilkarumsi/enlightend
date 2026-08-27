import { useEffect, useRef, useState } from "react";
import { useNavigate } from "react-router-dom";
import { useAuth } from "../auth";
import { api } from "../api";

/**
 * App Tour — a premium, animated onboarding for first-time users.
 * Features: swipe gestures, keyboard nav, inline reader excerpt,
 * working dark-mode toggle, and "Start Reading" deep-links to
 * the first chapter of the first story.
 * Shown once per device via localStorage; user can reopen from Profile.
 */

interface TourStep {
  id: number;
  title: string;
  body: string;
  significance?: string;
  cta?: { label: string; to?: string; action?: () => void; primary?: boolean };
}

const STEPS: TourStep[] = [
  {
    id: 1,
    title: "Welcome to enlightend",
    body: "A mobile-first reading app for Hindu sacred stories: Ramayana, Mahabharata, Krishna, Shiva, Devi, and the Sages. 503 stories across 6 collections, with new prose added regularly. Stories without full text yet are shown honestly as \"Coming soon.\"",
    significance: "Every chapter pairs its narrative with a dedicated significance section, the dharmic meaning, never folded into the story. Other retellings give you what happened; enlightend also tells you why it matters.",
    cta: { label: "Let's go", primary: true },
  },
  {
    id: 2,
    title: "The Library",
    body: "Stories are grouped by epic in traditional reading order. Each card shows the section, title, description, and your reading progress. Tap any story to open its chapters.",
    significance: "Progress always reads against the whole tradition, not just what's written. This is a physical library metaphor: you see the full shelf, the gaps, and your place on it.",
    cta: { label: "Continue", primary: true },
  },
  {
    id: 3,
    title: "The Reading Experience",
    body: "Chapters open in a distraction-free reader with generous line-height and a drop cap. Character names are tappable links. Later chapters show a one-line recap so you never lose the thread.",
    significance: "The Significance callout (warm saffron wash and quiet full border) is the app's signature component, reserved exclusively for dharmic meaning, with the same visual weight as the narrative itself.",
    cta: { label: "Continue", primary: true },
  },
  {
    id: 4,
    title: "My Journey",
    body: "Journey tracks your path through the tradition, story by story. Each shows a state marker: unread, in-progress, completed, or planned. Summary stats show stories completed, chapters read, and days returned this month.",
    significance: "No streaks, badges, or confetti. My Journey tracks progress the way a bookmark does, with the warmth and reverence of a well-worn shelf.",
    cta: { label: "Continue", primary: true },
  },
  {
    id: 5,
    title: "Your Space",
    body: "Profile is your personal corner: choose an avatar, adjust text size, and change your password. The chat assistant (the diya button at the bottom-right) answers questions about stories, characters, or where to start. It will not remember your reading history, only what you type.",
    significance: "Every preference is per-account and intentional. No system-detected dark mode, no auto-scaling. You choose how you read; the app adapts to you.",
    cta: { label: "Start Reading", to: "/", primary: true },
  },
];

const SWIPE_THRESHOLD = 50; // px — minimum distance to register a swipe

export default function AppTour({
  onComplete,
  startStep = 1,
}: {
  onComplete: () => void;
  startStep?: number;
}) {
  const navigate = useNavigate();
  const { user, updateProfile } = useAuth();
  const [step, setStep] = useState(startStep);
  const [direction, setDirection] = useState<"forward" | "backward">("forward");
  const panelRef = useRef<HTMLDivElement>(null);

  // Dark mode preview state — reflects the actual <html data-theme> attribute
  const [previewDark, setPreviewDark] = useState(
    () => document.documentElement.dataset.theme === "dark",
  );

  const current = STEPS[step - 1];
  const isLast = step === STEPS.length;
  const progress = (step / STEPS.length) * 100;

  const goNext = () => {
    if (step < STEPS.length) {
      setDirection("forward");
      setStep(step + 1);
    } else {
      finishTour();
    }
  };

  const goPrev = () => {
    if (step > 1) {
      setDirection("backward");
      setStep(step - 1);
    }
  };

  const skip = () => {
    localStorage.setItem("enlightend-tour-completed", "true");
    onComplete();
  };

  /** On tour completion, deep-link to the first chapter of the first story. */
  const finishTour = async () => {
    localStorage.setItem("enlightend-tour-completed", "true");
    onComplete();
    try {
      const stories = await api.stories();
      const firstWithContent = stories.find(
        (s) => s.contentStatus === "reviewed" || s.contentStatus === "generated",
      );
      if (firstWithContent) {
        const detail = await api.story(firstWithContent.id);
        if (detail.chapters.length > 0) {
          navigate(
            `/story/${firstWithContent.id}/chapter/${detail.chapters[0].id}`,
          );
          return;
        }
      }
    } catch {
      // If anything fails, the user just stays on the home page — fine.
    }
  };

  // Keep a ref so the keyboard handler always calls the latest finishTour
  const finishTourRef = useRef(finishTour);
  finishTourRef.current = finishTour;

  // ── Keyboard navigation ──────────────────────────────────────────────
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "ArrowRight") {
        if (step < STEPS.length) {
          setDirection("forward");
          setStep((s) => s + 1);
        } else {
          finishTourRef.current();
        }
      } else if (e.key === "ArrowLeft") {
        if (step > 1) {
          setDirection("backward");
          setStep((s) => s - 1);
        }
      } else if (e.key === "Escape") {
        localStorage.setItem("enlightend-tour-completed", "true");
        onComplete();
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [step, onComplete]);

  // ── Dark mode toggle (step 5) ────────────────────────────────────────
  const toggleDarkPreview = async () => {
    const next = !previewDark;
    setPreviewDark(next);
    // Apply visually so the user sees the theme change in real-time
    if (next) {
      document.documentElement.dataset.theme = "dark";
    } else {
      delete document.documentElement.dataset.theme;
    }
    // Persist to the server so it sticks after the tour ends
    if (user) {
      try {
        await updateProfile({ theme: next ? "dark" : "light" });
      } catch {
        // If the API call fails, the visual preview still showed — fine.
      }
    }
  };

  // ── Touch / swipe handlers ───────────────────────────────────────────
  const touchStart = useRef<{ x: number; y: number } | null>(null);

  const onTouchStart = (e: React.TouchEvent) => {
    const t = e.touches[0];
    touchStart.current = { x: t.clientX, y: t.clientY };
  };

  const onTouchEnd = (e: React.TouchEvent) => {
    if (!touchStart.current) return;
    const t = e.changedTouches[0];
    const dx = t.clientX - touchStart.current.x;
    const dy = t.clientY - touchStart.current.y;
    touchStart.current = null;
    // Only register horizontal swipes (ignore vertical scrolling)
    if (Math.abs(dx) > SWIPE_THRESHOLD && Math.abs(dx) > Math.abs(dy) * 1.5) {
      if (dx < 0) goNext();
      else goPrev();
    }
  };

  return (
    <div
      className="tour-overlay"
      role="dialog"
      aria-modal="true"
      aria-label="App tour"
      onTouchStart={onTouchStart}
      onTouchEnd={onTouchEnd}
    >
      <div
        className={`tour-panel ${direction}`}
        ref={panelRef}
        style={{ animationDirection: "normal" }}
      >
        {/* Progress indicator */}
        <div className="tour-progress" role="progressbar" aria-valuenow={step} aria-valuemin={1} aria-valuemax={STEPS.length} aria-label="Tour progress">
          <div className="tour-progress-track">
            <div className="tour-progress-fill" style={{ width: `${progress}%` }} />
          </div>
          <div className="tour-progress-dots" aria-hidden="true">
            {STEPS.map((_, i) => (
              <span key={i} className={`tour-progress-dot ${i < step ? "tour-progress-dot--done" : ""} ${i + 1 === step ? "tour-progress-dot--current" : ""}`} />
            ))}
          </div>
        </div>

        {/* Close button */}
        <button
          type="button"
          className="tour-close"
          onClick={skip}
          aria-label="Skip tour"
        >
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
            <line x1="18" y1="6" x2="6" y2="18" />
            <line x1="6" y1="6" x2="18" y2="18" />
          </svg>
        </button>

        {/* Step content */}
        <div className="tour-content enter-stagger">
          <header className="tour-header">
            <span className="tour-step-label">Step {step} of {STEPS.length}</span>
            <h1 className="tour-title">{current.title}</h1>
          </header>

          <div className="tour-body">
            <p className="tour-narrative">{current.body}</p>

            {/* Step 3 — inline reader excerpt showing the actual design */}
            {step === 3 && (
              <div className="tour-excerpt" aria-label="Example chapter excerpt">
                <div className="tour-excerpt-narrative">
                  <p>He flew like an arrow loosed from the bow of the wind itself, his shadow racing across the waves beneath him. The ocean trembled at his approach, and the fishes scattered from his path like stars from a comet.</p>
                </div>
                <aside className="tour-excerpt-significance">
                  <span className="tour-excerpt-sig-heading">Significance</span>
                  <p>The leap across the ocean is traditionally read as the power that awakens when one remembers one's own forgotten divinity.</p>
                </aside>
              </div>
            )}

            {/* Step 5 — working dark mode toggle */}
            {step === 5 && (
              <div className="tour-dark-toggle-row">
                <div>
                  <p className="tour-dark-label">Dark mode</p>
                  <p className="tour-dark-desc">Read by lamp-light instead of paper. Try it: the whole app changes right now.</p>
                </div>
                <button
                  type="button"
                  className="tour-dark-switch"
                  role="switch"
                  aria-checked={previewDark}
                  aria-label="Toggle dark mode"
                  onClick={toggleDarkPreview}
                >
                  <span className="tour-dark-thumb" />
                </button>
              </div>
            )}

            {current.significance && (
              <aside className="tour-significance" role="complementary" aria-label="Why this matters">
                <span className="tour-significance-heading">Significance</span>
                <p>{current.significance}</p>
              </aside>
            )}
          </div>

          {/* Navigation */}
          <footer className="tour-footer">
            <div className="tour-footer-left">
              {!isLast && step > 1 && (
                <button
                  type="button"
                  className="button-secondary tour-nav-prev"
                  onClick={goPrev}
                >
                  ← Back
                </button>
              )}
              {!isLast && (
                <button
                  type="button"
                  className="tour-nav-skip"
                  onClick={skip}
                >
                  Skip tour
                </button>
              )}
            </div>
            <button
              type="button"
              className={`button-primary tour-nav-next ${isLast ? "tour-nav-finish" : ""}`}
              onClick={goNext}
            >
              {current.cta?.label ?? (isLast ? "Start Reading" : "Continue")}
            </button>
          </footer>
        </div>
      </div>

      {/* Accessibility: skip link */}
      <a href="#main-content" className="sr-only tour-skip">
        Skip tour
      </a>
    </div>
  );
}
