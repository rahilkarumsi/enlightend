import SwiftUI

// Shared across every widget in this extension target. A standalone,
// minimal palette rather than importing the main app's Design folder:
// widget extensions compile as their own module/process, and
// duplicating a handful of hex constants here is simpler and more
// robust than trying to share Theme.swift/LibraryPalette.swift across
// targets. Values match LibraryPalette exactly.
//
// Note on lock screen widgets specifically: iOS forces its own
// monochrome tint over every .accessoryCircular/.accessoryRectangular/
// .accessoryInline widget for legibility against arbitrary wallpaper,
// so WidgetPalette's colors only really show through on the home
// screen families (.systemSmall/.systemMedium). Accessory-family
// views below still reference these colors (harmless — the system
// overrides them) rather than special-casing family, since it keeps
// one code path instead of two.
enum WidgetPalette {
    static let bgScreen = Color(hex: 0x1C140F)
    static let hairline = Color(hex: 0xF3E8D8, alpha: 0.14)
    static let textPrimary = Color(hex: 0xF3E8D8)
    static let textSecondary = Color(hex: 0xB7A489)
    static let textMuted = Color(hex: 0x8A7A65)
    static let accent = Color(hex: 0xE0932E)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

// Same two paths as the app icon / web BrandMark / iOS DiyaIcon — a
// small, deliberately duplicated copy (this target can't reach into the
// main app's LibraryHubView.swift where the original lives).
struct DiyaFlame: Shape {
    func path(in rect: CGRect) -> Path {
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: x / 24 * rect.width, y: y / 24 * rect.height)
        }
        var path = Path()
        path.move(to: pt(12, 3))
        path.addCurve(to: pt(10, 9), control1: pt(12, 6), control2: pt(10, 6.5))
        path.addCurve(to: pt(12, 11), control1: pt(10, 10.5), control2: pt(10.9, 11))
        path.addCurve(to: pt(14, 9), control1: pt(13.1, 11), control2: pt(14, 10.5))
        path.addCurve(to: pt(12, 3), control1: pt(14, 6.5), control2: pt(12, 6))
        path.closeSubpath()
        return path
    }
}

struct DiyaBowl: Shape {
    func path(in rect: CGRect) -> Path {
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: x / 24 * rect.width, y: y / 24 * rect.height)
        }
        var path = Path()
        path.move(to: pt(4, 15))
        path.addCurve(to: pt(12, 12.5), control1: pt(4, 13), control2: pt(7, 12.5))
        path.addCurve(to: pt(20, 15), control1: pt(17, 12.5), control2: pt(20, 13))
        path.addCurve(to: pt(12, 19.5), control1: pt(20, 17.5), control2: pt(16.5, 19.5))
        path.addCurve(to: pt(4, 15), control1: pt(7.5, 19.5), control2: pt(4, 17.5))
        path.closeSubpath()
        return path
    }
}

struct DiyaMark: View {
    var body: some View {
        ZStack {
            DiyaBowl().stroke(WidgetPalette.accent, lineWidth: 1.3)
            DiyaFlame().fill(WidgetPalette.accent)
        }
    }
}
