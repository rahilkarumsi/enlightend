import { useEffect, useRef, useState } from "react";

export type ListeningSpeed = "0.85x" | "1.0x" | "1.15x";
export type AmbientMode = "Off" | "Gentle" | "Immersive";

interface AudioCompanionProps {
  chapterTitle: string;
  storyTitle: string;
  epic: string;
  paragraphs: string[];
  currentParagraph: number;
  onParagraphChange: (index: number) => void;
  onClose?: () => void;
}

// Pure Web Audio API acoustic Tanpura synthesizer.
// Generates the classical Indian 4-string drone in memory without external audio files.
class WebTanpura {
  private ctx: AudioContext | null = null;
  private masterGain: GainNode | null = null;
  private isRunning = false;

  start(volume: number) {
    if (volume <= 0) {
      this.stop();
      return;
    }
    if (!this.ctx) {
      const AudioContextClass =
        window.AudioContext ||
        (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
      this.ctx = new AudioContextClass();
    }
    if (this.ctx.state === "suspended") {
      this.ctx.resume();
    }

    if (!this.isRunning) {
      this.setupDrone();
      this.isRunning = true;
    }

    if (this.masterGain && this.ctx) {
      this.masterGain.gain.setTargetAtTime(volume, this.ctx.currentTime, 0.1);
    }
  }

  private setupDrone() {
    if (!this.ctx) return;
    this.masterGain = this.ctx.createGain();
    this.masterGain.gain.setValueAtTime(0.001, this.ctx.currentTime);
    this.masterGain.connect(this.ctx.destination);

    // 4 strings: Pa (207.65 Hz), Sa (277.18 Hz), Sa (277.18 Hz), Low Sa (138.59 Hz)
    const strings = [
      { freq: 207.65, detune: -4 },
      { freq: 277.18, detune: 3 },
      { freq: 277.18, detune: -2 },
      { freq: 138.59, detune: 0 },
    ];

    strings.forEach((s) => {
      if (!this.ctx || !this.masterGain) return;
      const osc = this.ctx.createOscillator();
      const stringGain = this.ctx.createGain();

      osc.type = "sawtooth";
      osc.frequency.setValueAtTime(s.freq, this.ctx.currentTime);
      osc.detune.setValueAtTime(s.detune, this.ctx.currentTime);

      // Lowpass filter to shape the rich acoustic warmth
      const filter = this.ctx.createBiquadFilter();
      filter.type = "lowpass";
      filter.frequency.setValueAtTime(800, this.ctx.currentTime);
      filter.Q.setValueAtTime(2.5, this.ctx.currentTime);

      stringGain.gain.setValueAtTime(0.12, this.ctx.currentTime);

      osc.connect(filter);
      filter.connect(stringGain);
      stringGain.connect(this.masterGain);

      osc.start();
    });
  }

  stop() {
    if (this.masterGain && this.ctx) {
      this.masterGain.gain.setTargetAtTime(0.0001, this.ctx.currentTime, 0.15);
    }
  }

  destroy() {
    this.stop();
    if (this.ctx) {
      this.ctx.close();
      this.ctx = null;
    }
    this.isRunning = false;
  }
}

const tanpuraInstance = new WebTanpura();

export default function AudioCompanion({
  chapterTitle,
  storyTitle,
  epic,
  paragraphs,
  currentParagraph,
  onParagraphChange,
  onClose,
}: AudioCompanionProps) {
  const [isPlaying, setIsPlaying] = useState(false);
  const [speed, setSpeed] = useState<ListeningSpeed>("1.0x");
  const [ambientMode, setAmbientMode] = useState<AmbientMode>("Gentle");
  const [voice, setVoice] = useState<SpeechSynthesisVoice | null>(null);

  const utteranceRef = useRef<SpeechSynthesisUtterance | null>(null);
  const currentIdxRef = useRef(currentParagraph);
  currentIdxRef.current = currentParagraph;

  // Load best matching voice
  useEffect(() => {
    const pickVoice = () => {
      if (typeof window === "undefined" || !("speechSynthesis" in window)) return;
      const voices = window.speechSynthesis.getVoices();
      // Prioritize Indian English voice for cultural name pronunciation
      const inVoice =
        voices.find((v) => v.lang.includes("en-IN") || v.lang.includes("hi-IN")) ||
        voices.find((v) => v.lang.startsWith("en-GB")) ||
        voices.find((v) => v.lang.startsWith("en-US")) ||
        voices[0];
      if (inVoice) setVoice(inVoice);
    };

    pickVoice();
    if (typeof window !== "undefined" && "speechSynthesis" in window) {
      window.speechSynthesis.onvoiceschanged = pickVoice;
    }
  }, []);

  // Update ambient tanpura volume
  useEffect(() => {
    if (!isPlaying) {
      tanpuraInstance.stop();
      return;
    }
    const vol = ambientMode === "Off" ? 0 : ambientMode === "Gentle" ? 0.12 : 0.24;
    tanpuraInstance.start(vol);
  }, [isPlaying, ambientMode]);

  // Clean up on unmount
  useEffect(() => {
    return () => {
      if (typeof window !== "undefined" && "speechSynthesis" in window) {
        window.speechSynthesis.cancel();
      }
      tanpuraInstance.stop();
    };
  }, []);

  const speakParagraph = (idx: number) => {
    if (typeof window === "undefined" || !("speechSynthesis" in window)) return;
    window.speechSynthesis.cancel();

    if (idx >= paragraphs.length) {
      setIsPlaying(false);
      return;
    }

    const text = paragraphs[idx];
    const u = new SpeechSynthesisUtterance(text);
    if (voice) u.voice = voice;

    const rateMultiplier = speed === "0.85x" ? 0.88 : speed === "1.0x" ? 1.0 : 1.15;
    u.rate = rateMultiplier;
    u.pitch = 0.96;

    u.onend = () => {
      if (currentIdxRef.current < paragraphs.length - 1) {
        const next = currentIdxRef.current + 1;
        onParagraphChange(next);
        speakParagraph(next);
      } else {
        setIsPlaying(false);
      }
    };

    u.onerror = () => {
      setIsPlaying(false);
    };

    utteranceRef.current = u;
    window.speechSynthesis.speak(u);
  };

  const togglePlay = () => {
    if (isPlaying) {
      if (typeof window !== "undefined" && "speechSynthesis" in window) {
        window.speechSynthesis.cancel();
      }
      setIsPlaying(false);
    } else {
      setIsPlaying(true);
      speakParagraph(currentParagraph);
    }
  };

  const handlePrev = () => {
    if (currentParagraph > 0) {
      const prev = currentParagraph - 1;
      onParagraphChange(prev);
      if (isPlaying) speakParagraph(prev);
    }
  };

  const handleNext = () => {
    if (currentParagraph < paragraphs.length - 1) {
      const next = currentParagraph + 1;
      onParagraphChange(next);
      if (isPlaying) speakParagraph(next);
    }
  };

  return (
    <aside className="audio-companion-bar" aria-label="Sacred Audio Companion">
      <div className="audio-bar-inner">
        <div className="audio-bar-info">
          <div className="audio-bar-kicker">
            {epic.toUpperCase()} · {isPlaying ? "RECITING" : "AUDIO COMPANION"}
          </div>
          <div className="audio-bar-title">{chapterTitle}</div>
          <div className="audio-bar-sub">
            Paragraph {currentParagraph + 1} of {Math.max(1, paragraphs.length)} · {storyTitle}
          </div>
        </div>

        <div className="audio-bar-controls">
          <button
            type="button"
            className="audio-btn-icon"
            onClick={handlePrev}
            disabled={currentParagraph === 0}
            aria-label="Previous paragraph"
          >
            ←
          </button>

          <button
            type="button"
            className="audio-btn-play"
            onClick={togglePlay}
            aria-label={isPlaying ? "Pause audio" : "Play audio"}
          >
            {isPlaying ? "❚❚" : "▶"}
          </button>

          <button
            type="button"
            className="audio-btn-icon"
            onClick={handleNext}
            disabled={currentParagraph >= paragraphs.length - 1}
            aria-label="Next paragraph"
          >
            →
          </button>
        </div>

        <div className="audio-bar-settings">
          <div className="audio-pill-group">
            <span className="audio-pill-label">Speed:</span>
            {(["0.85x", "1.0x", "1.15x"] as ListeningSpeed[]).map((s) => (
              <button
                key={s}
                type="button"
                className={`audio-pill-btn ${speed === s ? "audio-pill-btn--active" : ""}`}
                onClick={() => {
                  setSpeed(s);
                  if (isPlaying) speakParagraph(currentParagraph);
                }}
              >
                {s}
              </button>
            ))}
          </div>

          <div className="audio-pill-group">
            <span className="audio-pill-label">Tanpura:</span>
            {(["Off", "Gentle", "Immersive"] as AmbientMode[]).map((m) => (
              <button
                key={m}
                type="button"
                className={`audio-pill-btn ${ambientMode === m ? "audio-pill-btn--active" : ""}`}
                onClick={() => setAmbientMode(m)}
              >
                {m}
              </button>
            ))}
          </div>

          {onClose && (
            <button
              type="button"
              className="audio-btn-close"
              onClick={onClose}
              aria-label="Close audio companion"
            >
              ✕
            </button>
          )}
        </div>
      </div>
    </aside>
  );
}
