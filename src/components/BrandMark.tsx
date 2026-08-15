// The app's mark: a diya (oil lamp) drawn from the same two accents as
// everything else in the system (Ink Maroon, Marigold Saffron), no third
// color, no shadow. Colors are fixed rather than themed through the
// --accent token (unlike most of the app) — the same deliberate
// fixed-palette exception DESIGN.md already grants the primary button and
// the significance callout — because the mark always sits inside its own
// Paper Raised badge circle (see .brand-mark-badge), never directly on a
// surface that could turn dark enough for Maroon to lose contrast.
export default function BrandMark({ size = 18 }: { size?: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 100 100"
      aria-hidden="true"
      focusable="false"
    >
      <path d="M5,64 Q50,52 95,64 Q50,82 5,64 Z" fill="#7a2e2e" />
      <path
        d="M50,23 C57,34 65,43 62,54 C60,61 40,61 38,54 C35,43 43,34 50,23 Z"
        fill="#b8741a"
      />
    </svg>
  );
}
