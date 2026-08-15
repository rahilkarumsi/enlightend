import SwiftUI

// A dedicated palette + type system for the redesigned Library screen,
// matching a user-provided HTML mockup exactly. Deliberately scoped to
// this one screen rather than folded into the app-wide Theme: it's a
// close cousin of Theme.Colors' Kajal/Saffron (same warm-dark family)
// but not identical, and introduces a second typeface (Fraunces +
// Inter) where the rest of the app holds to Charter everywhere. If
// this direction sticks, propagating it app-wide is its own decision,
// not one to make silently while redesigning a single screen.
enum LibraryPalette {
    static let bgOuter = Color(hex: 0x0B0906)
    static let bgScreen = Color(hex: 0x1C140F)
    static let bgCard = Color(hex: 0x2A2019)
    static let bgCardRaised = Color(hex: 0x332619)
    static let hairline = Color(hex: 0xF3E8D8, alpha: 0.08)
    static let hairlineStrong = Color(hex: 0xF3E8D8, alpha: 0.14)
    static let textPrimary = Color(hex: 0xF3E8D8)
    static let textSecondary = Color(hex: 0xB7A489)
    static let textMuted = Color(hex: 0x8A7A65)
    static let accent = Color(hex: 0xE0932E)
    static let accentDim = Color(hex: 0x8A5A22)
    static let accentTextOn = Color(hex: 0x2A1706)
    static let lampLit = Color(hex: 0xE0932E)
    static let lampUnlit = Color(hex: 0x4A3B2C)

    enum Font {
        static func frauncesRegular(_ size: CGFloat) -> SwiftUI.Font { .custom("Fraunces-Regular", size: size) }
        static func frauncesMedium(_ size: CGFloat) -> SwiftUI.Font { .custom("Fraunces-Medium", size: size) }
        static func frauncesSemiBold(_ size: CGFloat) -> SwiftUI.Font { .custom("Fraunces-SemiBold", size: size) }
        static func frauncesMediumItalic(_ size: CGFloat) -> SwiftUI.Font { .custom("Fraunces-MediumItalic", size: size) }
        static func interRegular(_ size: CGFloat) -> SwiftUI.Font { .custom("Inter-Regular", size: size) }
        static func interMedium(_ size: CGFloat) -> SwiftUI.Font { .custom("Inter-Medium", size: size) }
        static func interSemiBold(_ size: CGFloat) -> SwiftUI.Font { .custom("Inter-SemiBold", size: size) }
    }
}
