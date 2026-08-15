import { useEffect, useRef, useState, type CSSProperties, type ReactNode } from "react";

interface Props {
  children: ReactNode;
  className?: string;
  delay?: number;
}

// Scroll-driven entrance choreography for the landing page only — the one
// surface in the app rare enough per session to earn a slower, heavier
// reveal (Emil Kowalski's frequency rule: rare/first-time moments are
// where the delight budget lives). Everywhere else in the app uses the
// lighter mount-time .enter/.enter-stagger instead.
export default function Reveal({ children, className, delay = 0 }: Props) {
  const ref = useRef<HTMLDivElement>(null);
  const [visible, setVisible] = useState(false);

  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    // Reduced motion, no IntersectionObserver support, or the section is
    // already on screen at mount: skip straight to visible rather than
    // gating content behind a scroll transition that might never fire.
    const reduceMotion = window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
    if (reduceMotion || typeof IntersectionObserver === "undefined") {
      setVisible(true);
      return;
    }
    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) {
          setVisible(true);
          observer.disconnect();
        }
      },
      { threshold: 0.15, rootMargin: "0px 0px -8% 0px" },
    );
    observer.observe(el);
    return () => observer.disconnect();
  }, []);

  const style = delay ? ({ "--reveal-delay": `${delay}ms` } as CSSProperties) : undefined;

  return (
    <div
      ref={ref}
      className={"reveal" + (visible ? " reveal--visible" : "") + (className ? ` ${className}` : "")}
      style={style}
    >
      {children}
    </div>
  );
}
