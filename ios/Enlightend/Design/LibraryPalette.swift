import SwiftUI

// A dedicated palette + type system for the redesigned Library screen,
// matching a user-provided HTML mockup exactly. Deliberately scoped to
// this one screen rather than folded into the app-wide Theme: it's a
// close cousin of Theme.Colors' Kajal/Saffron (same warm-dark family)
// but not identical, and introduces a second typeface (Fraunces +
// Inter) where the rest of the app holds to Charter everywhere.
//
// Theme-aware as of the light-mode rollout: `isDark` is the single
// source of truth, kept in sync with the signed-in user's `theme` by
// AuthStore (see its `status` didSet) rather than SwiftUI's system
// light/dark environment — same per-account-preference rule the web
// app follows. Every color below is a computed `static var`, not a
// fixed `let`, precisely so a change to `isDark` shows up the next
// time any view referencing it re-renders, with no per-view plumbing
// needed. Light values are pulled directly from Theme.Colors (Paper /
// Ink / Maroon) rather than inventing a second light palette, so this
// screen's light mode stays visually identical to the rest of the
// app's light mode and to the web app's Paper theme.
enum LibraryPalette {
    static var isDark: Bool = true

    static var bgOuter: Color { isDark ? Color(hex: 0x0B0906) : Theme.Colors.paper }
    static var bgScreen: Color { isDark ? Color(hex: 0x1C140F) : Theme.Colors.paper }
    static var bgCard: Color { isDark ? Color(hex: 0x2A2019) : Theme.Colors.paperRaised }
    static var bgCardRaised: Color { isDark ? Color(hex: 0x332619) : Theme.Colors.paperRaised }
    static var hairline: Color { isDark ? Color(hex: 0xF3E8D8, alpha: 0.08) : Theme.Colors.hairline }
    static var hairlineStrong: Color { isDark ? Color(hex: 0xF3E8D8, alpha: 0.14) : Theme.Colors.ink.opacity(0.16) }
    static var textPrimary: Color { isDark ? Color(hex: 0xF3E8D8) : Theme.Colors.ink }
    static var textSecondary: Color { isDark ? Color(hex: 0xB7A489) : Theme.Colors.inkSoft }
    static var textMuted: Color { isDark ? Color(hex: 0x8A7A65) : Theme.Colors.inkFaint }
    // Accent duty: Saffron in dark mode (the flame against the dark),
    // Maroon in light mode — the same rule DESIGN.md's --accent token
    // follows on web.
    static var accent: Color { isDark ? Color(hex: 0xE0932E) : Theme.Colors.maroon }
    static var accentDim: Color { isDark ? Color(hex: 0x8A5A22) : Theme.Colors.maroonDark }
    static var accentTextOn: Color { isDark ? Color(hex: 0x2A1706) : Theme.Colors.paperRaised }
    static var lampLit: Color { isDark ? Color(hex: 0xE0932E) : Theme.Colors.maroon }
    static var lampUnlit: Color { isDark ? Color(hex: 0x4A3B2C) : Theme.Colors.hairline }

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
