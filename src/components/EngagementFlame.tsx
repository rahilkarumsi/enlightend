// The one deliberately data-driven visual in the app: the diya's flame
// (see BrandMark) grows taller and shifts from a dim ember to a bright
// marigold blaze as a reader completes more chapters, returns on more
// days, and finishes more quizzes (src/api.ts's flame(), computed
// server-side in computeFlameIntensity). It stays a single ambient 0..1
// number with no attached count, level, or label — PRODUCT.md rules out
// streaks/badges/confetti, so this reads as the app's own brand mark
// quietly deepening rather than a gamification widget bolted on next to
// it. The bowl underneath never changes; only the flame does.
const EMBER: [number, number, number] = [138, 90, 58];
const SAFFRON: [number, number, number] = [184, 116, 26];
const BLAZE: [number, number, number] = [242, 169, 59];

function lerp(a: number, b: number, t: number) {
  return a + (b - a) * t;
}

function lerpColor(
  c1: [number, number, number],
  c2: [number, number, number],
  t: number,
): [number, number, number] {
  return [lerp(c1[0], c2[0], t), lerp(c1[1], c2[1], t), lerp(c1[2], c2[2], t)];
}

function flameColor(t: number): [number, number, number] {
  return t < 0.5
    ? lerpColor(EMBER, SAFFRON, t / 0.5)
    : lerpColor(SAFFRON, BLAZE, (t - 0.5) / 0.5);
}

function rgb([r, g, b]: [number, number, number]) {
  return `rgb(${Math.round(r)}, ${Math.round(g)}, ${Math.round(b)})`;
}

function rgba([r, g, b]: [number, number, number], a: number) {
  return `rgba(${Math.round(r)}, ${Math.round(g)}, ${Math.round(b)}, ${a})`;
}

export default function EngagementFlame({
  size = 18,
  intensity,
}: {
  size?: number;
  intensity: number;
}) {
  const t = Math.max(0, Math.min(1, intensity));
  const scaleX = lerp(0.86, 1.12, t);
  const scaleY = lerp(0.7, 1.3, t);
  const color = flameColor(t);
  const glowOpacity = lerp(0, 0.5, t);
  const glowBlur = lerp(0, 5, t);

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 100 100"
      aria-hidden="true"
      focusable="false"
    >
      <path d="M5,64 Q50,52 95,64 Q50,82 5,64 Z" fill="#7a2e2e" />
      <g
        style={{
          transform: `translate(50px, 58px) scale(${scaleX}, ${scaleY}) translate(-50px, -58px)`,
        }}
      >
        <path
          d="M50,23 C57,34 65,43 62,54 C60,61 40,61 38,54 C35,43 43,34 50,23 Z"
          fill={rgb(color)}
          style={
            glowOpacity > 0.01
              ? { filter: `drop-shadow(0 0 ${glowBlur}px ${rgba(color, glowOpacity)})` }
              : undefined
          }
        />
      </g>
    </svg>
  );
}
