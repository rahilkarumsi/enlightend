import { useEffect, useRef, useState } from "react";
import BrandMark from "./BrandMark";

/**
 * App Tour — a premium, animated onboarding for first-time users.
 * Matches the app's design system: Charter serif, Paper/Maroon/Saffron,
 * flat elevation, significance-callout treatment, spring-physics motion.
 * Shown once per device via localStorage; user can reopen from Profile.
 */

interface TourStep {
  id: number;
  title: string;
  body: string;
  significance?: string;
  illustration: React.ReactNode;
  cta?: { label: string; to?: string; action?: () => void; primary?: boolean };
  spotlight?: string; // CSS selector to highlight (optional future enhancement)
}

const STEPS: TourStep[] = [
  {
    id: 1,
    title: "Welcome to enlightend",
    body: "A mobile-first reading app for Hindu sacred stories — itihasa and Puranic narrative — presented as chapter-based, ebook-style experiences. The catalog spans 503 stories across 6 collections; 212 have full prose today, and the rest are shown honestly as \"Coming soon\" while the library grows.",
    significance: "Story and meaning, together. Every chapter pairs its narrative with a dedicated significance section — the dharmic or spiritual meaning, never optional, never folded into the story text. Other retellings give you what happened; enlightend also tells you why it matters.",
    illustration: (
      <div className="tour-illustration tour-illustration--welcome" aria-hidden="true">
        <span className="tour-brand-mark" aria-hidden="true">
          <BrandMark size={56} />
        </span>
      </div>
    ),
    cta: { label: "Begin", primary: true },
  },
  {
    id: 2,
    title: "The Library",
    body: "Home groups stories by epic — Ramayana, Mahabharata, Krishna, Shiva, Devi, Sages & Devotees — in the traditional reading order. Each card shows the section (kanda/parva), title, description, and your reading progress. Stories without prose yet are muted with a \"Coming soon\" pill so the full scope of the tradition stays visible, not hidden.",
    significance: "Progress always reads against the whole tradition, not just what's written. This is a physical library metaphor, not a feed — you see the full shelf, the gaps, and your place on it.",
    illustration: (
      <div className="tour-illustration tour-illustration--library" aria-hidden="true">
        <div className="tour-demo-cards">
          <div className="tour-demo-card">
            <span className="tour-demo-seq">1</span>
            <div className="tour-demo-main">
              <span className="tour-demo-epic">Bala Kanda</span>
              <strong>Ram's Birth and Youth</strong>
              <p>Covers: the birth of Ram and his brothers...</p>
              <div className="tour-demo-progress">
                <div className="tour-demo-track"><div className="tour-demo-fill" style={{ width: "60%" }} /></div>
                <span>3 of 5 chapters</span>
              </div>
            </div>
          </div>
          <div className="tour-demo-card tour-demo-card--planned">
            <span className="tour-demo-seq">2</span>
            <div className="tour-demo-main">
              <span className="tour-demo-epic">Ayodhya Kanda</span>
              <strong>The Exile Begins</strong>
              <p>Covers: Kaikeyi's two boons, Dasharatha's grief...</p>
              <span className="tour-demo-planned">Coming soon</span>
            </div>
          </div>
        </div>
      </div>
    ),
    cta: { label: "Continue", primary: true },
  },
  {
    id: 3,
    title: "The Reading Experience",
    body: "Chapters open in a distraction-free reader. The narrative text uses a generous line-height and a drop cap on the first paragraph — it reads like a well-set book. Character names are tappable links to their pages. Chapters after the first show a one-line recap so you never lose the thread.",
    significance: "The Significance callout (saffron wash, left border) is the app's signature component — reserved exclusively for dharmic meaning. It carries the same visual weight as the narrative itself, never an afterthought.",
    illustration: (
      <div className="tour-illustration tour-illustration--reader" aria-hidden="true">
        <div className="tour-demo-reader">
          <p className="tour-demo-recap"><span className="tour-demo-recap-label">Previously</span> Hanuman, reminded of his forgotten powers by Jambavan, has launched himself from Mount Mahendra toward Lanka.</p>
          <p className="tour-demo-narrative">He flew like an arrow loosed from the bow of the wind itself, his shadow racing across the waves beneath him...</p>
          <aside className="tour-demo-significance">
            <span className="tour-demo-sig-heading">Significance</span>
            <p>The three encounters over the ocean are traditionally read as a complete teaching on obstacles...</p>
          </aside>
        </div>
      </div>
    ),
    cta: { label: "Continue", primary: true },
  },
  {
    id: 4,
    title: "My Journey",
    body: "Journey tracks your path through the tradition — epic by epic, section by section, story by story. Each story shows a state marker: unread (hairline dot), in-progress (half-filled saffron), completed (solid maroon), or planned (dashed). Summary stats show stories completed, in progress, chapters read, and days you've returned this month.",
    significance: "No streaks, badges, or confetti — this isn't Duolingo for scripture. My Journey tracks progress the way a bookmark does, with the warmth and reverence of a well-worn shelf.",
    illustration: (
      <div className="tour-illustration tour-illustration--journey" aria-hidden="true">
        <div className="tour-demo-journey">
          <div className="tour-demo-journey-stats">
            <div className="tour-demo-stat"><span className="tour-demo-stat-value">7</span><span className="tour-demo-stat-label">stories journeyed through</span></div>
            <div className="tour-demo-stat"><span className="tour-demo-stat-value">3</span><span className="tour-demo-stat-label">stories on the path</span></div>
            <div className="tour-demo-stat"><span className="tour-demo-stat-value">24</span><span className="tour-demo-stat-label">chapters read</span></div>
          </div>
          <div className="tour-demo-journey-grid">
            <div className="tour-demo-journey-card tour-demo-journey-card--completed">
              <span className="tour-demo-journey-mark" />
              <span className="tour-demo-journey-title">Hanuman's Leap to Lanka</span>
              <span className="tour-demo-journey-state">Journeyed through</span>
            </div>
            <div className="tour-demo-journey-card tour-demo-journey-card--in-progress">
              <span className="tour-demo-journey-mark" />
              <span className="tour-demo-journey-title">The War with Ravana</span>
              <span className="tour-demo-journey-state">On the path · chapter 2 of 5</span>
            </div>
            <div className="tour-demo-journey-card tour-demo-journey-card--planned">
              <span className="tour-demo-journey-mark" />
              <span className="tour-demo-journey-title">Sita's Exile to the Forest</span>
              <span className="tour-demo-journey-state">Coming soon</span>
            </div>
          </div>
        </div>
      </div>
    ),
    cta: { label: "Continue", primary: true },
  },
  {
    id: 5,
    title: "Your Space",
    body: "Profile is your personal corner: choose an avatar, toggle dark mode (read by lamp-light instead of paper), adjust text size (Small / Medium / Large), and change your password. The chat assistant (diya button, bottom-right) answers questions about stories, characters, or where to start — it won't remember your reading history, only what you type.",
    significance: "Every preference is per-account and intentional — no system-detected dark mode, no auto-scaling. You choose how you read; the app adapts to you, not the other way around.",
    illustration: (
      <div className="tour-illustration tour-illustration--profile" aria-hidden="true">
        <div className="tour-demo-profile">
          <div className="tour-demo-avatar-picker" role="group" aria-label="Choose an avatar">
            {["����", "�������", "����", "����", "����"].map((a) => (
              <button key={a} className="tour-demo-avatar" aria-pressed="false">{a}</button>
            ))}
          </div>
          <div className="tour-demo-theme-row">
            <div>
              <p className="tour-demo-theme-label">Dark mode</p>
              <p className="tour-demo-theme-desc">Read by lamp-light instead of paper.</p>
            </div>
            <button className="tour-demo-theme-switch" aria-label="Dark mode" role="switch" aria-checked="false">
              <span className="tour-demo-theme-thumb" />
            </button>
          </div>
          <div className="tour-demo-text-size">
            <p className="tour-demo-theme-label">Text size</p>
            <div className="tour-demo-size-options">
              <button className="tour-demo-size-btn">Small</button>
              <button className="tour-demo-size-btn tour-demo-size-btn--active">Medium</button>
              <button className="tour-demo-size-btn">Large</button>
            </div>
          </div>
        </div>
      </div>
    ),
    cta: { label: "Start Reading", to: "/", primary: true },
  },
];

export default function AppTour({
  onComplete,
  startStep = 1,
}: {
  onComplete: () => void;
  startStep?: number;
}) {
  const [step, setStep] = useState(startStep);
  const [direction, setDirection] = useState<"forward" | "backward">("forward");
  const [mounted, setMounted] = useState(false);
  const panelRef = useRef<HTMLDivElement>(null);
  const prevStepRef = useRef(step);

  // Trigger entrance animation on mount and step change
  useEffect(() => {
    setMounted(true);
  }, []);

  useEffect(() => {
    if (!mounted) return;
    const dir: "forward" | "backward" = step > prevStepRef.current ? "forward" : "backward";
    setDirection(dir);
    prevStepRef.current = step;
  }, [step, mounted]);

  const goNext = () => {
    if (step < STEPS.length) setStep(step + 1);
    else {
      localStorage.setItem("enlightend-tour-completed", "true");
      onComplete();
    }
  };

  const goPrev = () => {
    if (step > 1) setStep(step - 1);
  };

  const current = STEPS[step - 1];
  const isLast = step === STEPS.length;
  const progress = (step / STEPS.length) * 100;

  if (!mounted) return null;

  return (
    <div className="tour-overlay" role="dialog" aria-modal="true" aria-label="App tour">
      <div
        className={`tour-panel ${direction}`}
        ref={panelRef}
        style={{ animationDirection: direction === "backward" ? "reverse" : "normal" }}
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
          onClick={() => {
            localStorage.setItem("enlightend-tour-completed", "true");
            onComplete();
          }}
          aria-label="Skip tour"
        >
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
            <line x1="18" y1="6" x2="6" y2="18" />
            <line x1="6" y1="6" x2="18" y2="18" />
          </svg>
        </button>

        {/* Step content */}
        <div className="tour-content enter-stagger">
          <div className="tour-illustration-wrapper">
            {current.illustration}
          </div>

          <header className="tour-header">
            <span className="tour-step-label">Step {step} of {STEPS.length}</span>
            <h1 className="tour-title">{current.title}</h1>
          </header>

          <div className="tour-body">
            <p className="tour-narrative">{current.body}</p>
            {current.significance && (
              <aside className="tour-significance" role="complementary" aria-label="Why this matters">
                <span className="tour-significance-heading">Significance</span>
                <p>{current.significance}</p>
              </aside>
            )}
          </div>

          {/* Navigation */}
          <footer className="tour-footer">
            {!isLast && step > 1 && (
              <button
                type="button"
                className="button-secondary tour-nav-prev"
                onClick={goPrev}
              >
                ← Back
              </button>
            )}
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