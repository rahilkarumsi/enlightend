import SwiftUI

// Native counterpart to src/components/EngagementFlame.tsx: same three
// color stops and the same scale/glow curve, so the flame reads
// identically whether a reader is on web or in the app. The bowl
// (DiyaFlame/DiyaBowl, defined in LibraryHubView.swift) never changes —
// only the flame's size, color, and glow respond to `intensity`, a
// single ambient 0...1 value from APIClient.flame(). No count, level,
// or label is ever shown alongside it — see the server-side comment on
// computeFlameIntensity for why.
struct EngagementFlame: View {
    var size: CGFloat = 18
    var intensity: Double

    private static let ember = (r: 138.0, g: 90.0, b: 58.0)
    private static let saffron = (r: 184.0, g: 116.0, b: 26.0)
    private static let blaze = (r: 242.0, g: 169.0, b: 59.0)

    // The flame's own base sits at y=11 within DiyaFlame's 0...24 path
    // space, just above where DiyaBowl's opening begins at y=12.5 —
    // scaling anchored here keeps the flame rooted at the bowl instead
    // of growing from its own center.
    private static let flameBaseAnchor = UnitPoint(x: 0.5, y: 11.0 / 24.0)

    private var t: Double { min(1, max(0, intensity)) }

    private func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }

    private func lerpColor(
        _ c1: (r: Double, g: Double, b: Double),
        _ c2: (r: Double, g: Double, b: Double),
        _ t: Double
    ) -> (r: Double, g: Double, b: Double) {
        (lerp(c1.r, c2.r, t), lerp(c1.g, c2.g, t), lerp(c1.b, c2.b, t))
    }

    private var flameColor: Color {
        let c = t < 0.5
            ? lerpColor(Self.ember, Self.saffron, t / 0.5)
            : lerpColor(Self.saffron, Self.blaze, (t - 0.5) / 0.5)
        return Color(.sRGB, red: c.r / 255, green: c.g / 255, blue: c.b / 255, opacity: 1)
    }

    private var scaleX: CGFloat { CGFloat(lerp(0.86, 1.12, t)) }
    private var scaleY: CGFloat { CGFloat(lerp(0.7, 1.3, t)) }
    private var glowOpacity: Double { lerp(0, 0.5, t) }
    private var glowRadius: CGFloat { CGFloat(lerp(0, 3, t)) * (size / 18) }

    var body: some View {
        ZStack {
            DiyaBowl().stroke(LibraryPalette.accent, lineWidth: max(1, size * 0.07))
            DiyaFlame()
                .fill(flameColor)
                .scaleEffect(x: scaleX, y: scaleY, anchor: Self.flameBaseAnchor)
                .shadow(color: flameColor.opacity(glowOpacity), radius: glowRadius)
        }
        .frame(width: size, height: size)
    }
}
