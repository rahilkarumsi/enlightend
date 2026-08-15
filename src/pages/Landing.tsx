import { useEffect, useRef } from "react";
import { Link } from "react-router-dom";
import { gsap } from "gsap";
import { ScrollTrigger } from "gsap/ScrollTrigger";
import Lenis from "lenis";

gsap.registerPlugin(ScrollTrigger);

const COLLECTIONS = [
  { name: "Ramayana", count: 19, note: "The exile, the war for Sita, the return" },
  { name: "Mahabharata", count: 47, note: "The war that ends an age" },
  { name: "Krishna", count: 31, note: "From Vrindavan to the Gita" },
  { name: "Shiva", count: 17, note: "The ascetic and the household god" },
  { name: "Devi", count: 13, note: "The goddess in her many forms" },
  { name: "Sages & Devotees", count: 25, note: "The keepers of the tradition" },
];

export default function Landing() {
  const root = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduce || !root.current) return;

    const lenis = new Lenis({ duration: 1.2 });
    lenis.on("scroll", ScrollTrigger.update);
    const tick = (time: number) => lenis.raf(time * 1000);
    gsap.ticker.add(tick);
    gsap.ticker.lagSmoothing(0);

    const ctx = gsap.context(() => {
      gsap.from(".lp-nav", {
        opacity: 0,
        duration: 0.9,
        ease: "power3.out",
        delay: 0.15,
      });
      gsap.from(".lp-hero-text > *", {
        opacity: 0,
        y: 26,
        duration: 0.9,
        ease: "power3.out",
        stagger: 0.14,
        delay: 0.3,
      });

      // Hero parallax: the photograph drifts and slowly swells while the
      // line above it lifts away at a different rate.
      gsap.to(".lp-hero-media img", {
        yPercent: 12,
        scale: 1.08,
        ease: "none",
        scrollTrigger: {
          trigger: ".lp-hero",
          start: "top top",
          end: "bottom top",
          scrub: true,
        },
      });
      gsap.to(".lp-hero-text", {
        yPercent: -36,
        opacity: 0,
        ease: "none",
        scrollTrigger: {
          trigger: ".lp-hero",
          start: "top top",
          end: "72% top",
          scrub: true,
        },
      });

      gsap.from(".lp-statement > *", {
        opacity: 0,
        y: 28,
        duration: 0.85,
        ease: "power3.out",
        stagger: 0.13,
        scrollTrigger: { trigger: ".lp-statement", start: "top 72%" },
      });

      // Held section: pins for ~1.6 viewports while the first line gives
      // way to the second and the photograph slowly closes in.
      gsap.set(".lp-held-line--second", { opacity: 0, y: 20 });
      gsap
        .timeline({
          scrollTrigger: {
            trigger: ".lp-held",
            start: "top top",
            end: "+=160%",
            pin: true,
            scrub: true,
          },
        })
        .to(".lp-held-media img", { scale: 1.08, ease: "none", duration: 1 }, 0)
        .to(".lp-held-line--first", { opacity: 0, y: -20, ease: "none", duration: 0.25 }, 0.3)
        .to(".lp-held-line--second", { opacity: 1, y: 0, ease: "none", duration: 0.25 }, 0.5);

      gsap.from(".lp-index-title", {
        opacity: 0,
        y: 24,
        duration: 0.8,
        ease: "power3.out",
        scrollTrigger: { trigger: ".lp-index", start: "top 72%" },
      });
      gsap.from(".lp-index-row", {
        opacity: 0,
        y: 22,
        duration: 0.7,
        ease: "power3.out",
        stagger: 0.12,
        scrollTrigger: { trigger: ".lp-index-list", start: "top 78%" },
      });
      gsap.from(".lp-index-note", {
        opacity: 0,
        duration: 0.8,
        ease: "power3.out",
        scrollTrigger: { trigger: ".lp-index-note", start: "top 88%" },
      });

      gsap.from(".lp-close > *", {
        opacity: 0,
        y: 24,
        duration: 0.85,
        ease: "power3.out",
        stagger: 0.13,
        scrollTrigger: { trigger: ".lp-close", start: "top 78%" },
      });
    }, root);

    return () => {
      ctx.revert();
      gsap.ticker.remove(tick);
      lenis.destroy();
    };
  }, []);

  return (
    <div className="lp" ref={root}>
      <header className="lp-nav">
        <span className="lp-mark">enlightend</span>
        <nav className="lp-nav-links">
          <Link to="/login" viewTransition>
            Sign in
          </Link>
          <Link to="/signup" className="lp-nav-cta" viewTransition>
            Create an account
          </Link>
        </nav>
      </header>

      <section className="lp-hero">
        <div className="lp-hero-media" aria-hidden="true">
          <img src="/images/diya-hero.jpg" alt="" />
        </div>
        <div className="lp-hero-text">
          <h1>You have heard these stories before.</h1>
          <p className="lp-hero-sub">Now read them whole.</p>
          <div className="lp-hero-ctas">
            <Link to="/signup" className="lp-btn-light" viewTransition>
              Create an account
            </Link>
            <Link to="/login" className="lp-link-light" viewTransition>
              Sign in
            </Link>
          </div>
        </div>
      </section>

      <section className="lp-statement">
        <h2>Story and meaning, together.</h2>
        <p>
          enlightend retells the itihasa and the Puranas in short chapters,
          and pairs every one of them with its significance: the dharma the
          story carries. What happened, and why it matters.
        </p>
      </section>

      <section className="lp-held">
        <div className="lp-held-media" aria-hidden="true">
          <img src="/images/temple-band.jpg" alt="" />
        </div>
        <div className="lp-held-lines">
          <p className="lp-held-line lp-held-line--first">
            Every chapter is told twice.
          </p>
          <p className="lp-held-line lp-held-line--second">
            Once as story, once as meaning.
          </p>
        </div>
      </section>

      <section className="lp-index">
        <h2 className="lp-index-title">Six collections, one library.</h2>
        <ul className="lp-index-list">
          {COLLECTIONS.map((c) => (
            <li key={c.name} className="lp-index-row">
              <span className="lp-index-name">{c.name}</span>
              <span className="lp-index-desc">{c.note}</span>
              <span className="lp-index-count">{c.count}</span>
            </li>
          ))}
        </ul>
        <p className="lp-index-note">
          152 stories are catalogued. Twelve are written in full today, all
          in the Ramayana. The rest are shown honestly as coming soon while
          the library grows.
        </p>
      </section>

      <section className="lp-close">
        <h2>Begin with a single chapter.</h2>
        <div className="lp-close-ctas">
          <Link to="/signup" className="button-primary" viewTransition>
            Create an account
          </Link>
          <Link to="/login" className="button-secondary" viewTransition>
            Sign in
          </Link>
        </div>
      </section>

      <footer className="lp-footer">
        <p>
          Every retelling here is a first draft awaiting human review for
          accuracy and faithfulness.
        </p>
        <p className="lp-footer-credits">
          Photographs by{" "}
          <a
            href="https://unsplash.com/@dilipr_13"
            target="_blank"
            rel="noopener noreferrer"
          >
            Dilip Rathod
          </a>{" "}
          and{" "}
          <a
            href="https://unsplash.com/@suhashanjar"
            target="_blank"
            rel="noopener noreferrer"
          >
            Suhas Hanjar
          </a>
        </p>
      </footer>
    </div>
  );
}
