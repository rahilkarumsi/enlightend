import { useEffect, useRef, useState } from "react";
import type { SacredShloka } from "../shlokas";
import ShareContemplationModal from "./ShareContemplationModal";

interface Props {
  shloka: SacredShloka;
}

export default function SacredShlokaCard({ shloka }: Props) {
  const [isPlaying, setIsPlaying] = useState(false);
  const [showPadaChedha, setShowPadaChedha] = useState(false);
  const [showShare, setShowShare] = useState(false);
  const audioCtxRef = useRef<AudioContext | null>(null);
  const masterGainRef = useRef<GainNode | null>(null);

  // Clean up audio on unmount
  useEffect(() => {
    return () => {
      if (window.speechSynthesis) {
        window.speechSynthesis.cancel();
      }
      if (audioCtxRef.current && audioCtxRef.current.state !== "closed") {
        audioCtxRef.current.close().catch(() => {});
      }
    };
  }, [shloka.id]);

  const startTanpuraHarmonics = () => {
    try {
      const AudioCtx = window.AudioContext || (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
      if (!AudioCtx) return;
      const ctx = new AudioCtx();
      audioCtxRef.current = ctx;

      const master = ctx.createGain();
      master.gain.setValueAtTime(0.001, ctx.currentTime);
      master.gain.exponentialRampToValueAtTime(0.08, ctx.currentTime + 1.2);
      master.connect(ctx.destination);
      masterGainRef.current = master;

      // Base tanpura frequencies (C# / 138.6 Hz Sa + 207.6 Hz Pa)
      const pitches = [138.6, 207.6, 277.2];
      pitches.forEach((freq, i) => {
        const osc = ctx.createOscillator();
        const gain = ctx.createGain();
        osc.type = i === 1 ? "sine" : "triangle";
        osc.frequency.setValueAtTime(freq, ctx.currentTime);

        // Gentle natural pitch drift
        const lfo = ctx.createOscillator();
        const lfoGain = ctx.createGain();
        lfo.frequency.setValueAtTime(0.2 + i * 0.1, ctx.currentTime);
        lfoGain.gain.setValueAtTime(0.6, ctx.currentTime);
        lfo.connect(osc.frequency);
        lfo.start();

        gain.gain.setValueAtTime(0.2 / (i + 1), ctx.currentTime);
        osc.connect(gain);
        gain.connect(master);
        osc.start();
      });
    } catch {
      // AudioContext unavailable or blocked
    }
  };

  const stopTanpuraHarmonics = () => {
    if (masterGainRef.current && audioCtxRef.current) {
      try {
        const ctx = audioCtxRef.current;
        masterGainRef.current.gain.setValueAtTime(masterGainRef.current.gain.value, ctx.currentTime);
        masterGainRef.current.gain.exponentialRampToValueAtTime(0.0001, ctx.currentTime + 0.8);
        setTimeout(() => {
          if (ctx.state !== "closed") {
            ctx.close().catch(() => {});
          }
        }, 900);
      } catch {
        // Ignore
      }
    }
  };

  const toggleChant = () => {
    if (isPlaying) {
      if (window.speechSynthesis) {
        window.speechSynthesis.cancel();
      }
      stopTanpuraHarmonics();
      setIsPlaying(false);
      return;
    }

    if (!("speechSynthesis" in window)) {
      alert("Speech synthesis is not supported in this browser.");
      return;
    }

    window.speechSynthesis.cancel();
    startTanpuraHarmonics();

    const utterance = new SpeechSynthesisUtterance(shloka.chantText);
    const voices = window.speechSynthesis.getVoices();
    const chantVoice =
      voices.find((v) => v.lang.startsWith("hi") || v.lang.startsWith("sa")) ||
      voices.find((v) => v.lang === "en-IN") ||
      voices[0];

    if (chantVoice) {
      utterance.voice = chantVoice;
      utterance.lang = chantVoice.lang;
    }

    utterance.rate = 0.72; // Unhurried, solemn meditative cadence
    utterance.pitch = 0.88; // Reverent resonant pitch

    utterance.onstart = () => {
      setIsPlaying(true);
    };

    utterance.onend = () => {
      stopTanpuraHarmonics();
      setIsPlaying(false);
    };

    utterance.onerror = () => {
      stopTanpuraHarmonics();
      setIsPlaying(false);
    };

    window.speechSynthesis.speak(utterance);
  };

  return (
    <div className="shloka-card enter" aria-label={`Sacred Shloka: ${shloka.title}`}>
      <div className="shloka-card-header">
        <div className="shloka-card-badge">
          <span className="shloka-card-flame" aria-hidden="true">🪔</span>
          <span className="shloka-card-label">SACRED SHLOKA</span>
          <span className="shloka-card-source">· {shloka.source}</span>
        </div>

        <div style={{ display: "flex", alignItems: "center", gap: "0.5rem" }}>
          <button
            type="button"
            className="shloka-chant-btn"
            style={{ background: "transparent" }}
            onClick={() => setShowShare(true)}
            aria-label="Share contemplation card"
          >
            <span>Share Card</span>
          </button>
          <button
            type="button"
            className={`shloka-chant-btn ${isPlaying ? "shloka-chant-btn--playing" : ""}`}
            onClick={toggleChant}
            aria-label={isPlaying ? "Stop sacred chanting" : "Listen to sacred chanting"}
          >
            <span className="shloka-chant-icon" aria-hidden="true">
              {isPlaying ? "⏹" : "▶"}
            </span>
            <span>{isPlaying ? "Chanting…" : "Listen to Chanting"}</span>
          </button>
        </div>
      </div>

      <ShareContemplationModal
        isOpen={showShare}
        onClose={() => setShowShare(false)}
        data={{
          title: shloka.title,
          source: shloka.source,
          devanagari: shloka.devanagari,
          iast: shloka.iast,
          quote: shloka.translation,
        }}
      />

      <h3 className="shloka-card-title">{shloka.title}</h3>

      {/* Devanagari Script */}
      <div className="shloka-devanagari" lang="sa">
        {shloka.devanagari.split("\n").map((line, idx) => (
          <p key={idx} className="shloka-devanagari-line">
            {line}
          </p>
        ))}
      </div>

      {/* IAST Transliteration */}
      <div className="shloka-iast">
        {shloka.iast.split("\n").map((line, idx) => (
          <p key={idx} className="shloka-iast-line">
            {line}
          </p>
        ))}
      </div>

      {/* English Translation */}
      <p className="shloka-translation">"{shloka.translation}"</p>

      {/* Pada-Chedha Word Breakdown Accordion */}
      <div className="shloka-pada-section">
        <button
          type="button"
          className="shloka-pada-toggle"
          onClick={() => setShowPadaChedha((v) => !v)}
          aria-expanded={showPadaChedha}
        >
          <span>Word-by-Word Breakdown (Pada-Chedha)</span>
          <span className="shloka-pada-arrow">{showPadaChedha ? "▲" : "▼"}</span>
        </button>

        {showPadaChedha && (
          <div className="shloka-pada-grid enter">
            {shloka.padaChedha.map((pada, idx) => (
              <div key={idx} className="shloka-pada-item">
                <span className="shloka-pada-sanskrit" lang="sa">
                  {pada.sanskrit}
                </span>
                <span className="shloka-pada-word">{pada.word}</span>
                <span className="shloka-pada-meaning">{pada.meaning}</span>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
