import SwiftUI

// Color and type tokens mirrored from DESIGN.md. Light-mode values only
// for now — dark mode in this product is a per-account preference read
// from `user.theme`, never `prefers-color-scheme` / system appearance,
// so it will be wired up later as explicit app state, not via
// SwiftUI's automatic light/dark environment.
enum Theme {
    enum Colors {
        static let paper = Color(hex: 0xFAF6EE)
        static let paperRaised = Color(hex: 0xFFFFFF)
        static let ink = Color(hex: 0x2B2118)
        static let inkSoft = Color(hex: 0x6B5D4F)
        static let inkFaint = Color(hex: 0x9C8D7C)
        static let maroon = Color(hex: 0x7A2E2E)
        static let maroonDark = Color(hex: 0x5F2323)
        static let saffron = Color(hex: 0xB8741A)
        static let saffronText = Color(hex: 0x8D5914)
        static let saffronWash = Color(hex: 0xF7ECD9)
        static let hairline = Color(hex: 0xE4DCCC)

        // Kajal — lamp-black. Always the Landing page's ground in the
        // web app; used here for the launch animation, which lives in
        // the same fully-dark brand register rather than the reading
        // app's Paper ground.
        static let kajal = Color(hex: 0x17110B)

        // The `--accent` token: Maroon at rest. In dark mode this
        // becomes Saffron (DESIGN.md's accent-duty rule) once theme
        // state exists; hardcoded to Maroon until then.
        static let accent = maroon
    }

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 10
        static let pill: CGFloat = 999
    }

    enum Spacing {
        static let xs: CGFloat = 8
        static let sm: CGFloat = 14
        static let md: CGFloat = 20
        static let lg: CGFloat = 32
        static let xl: CGFloat = 40
    }

    // Charter ships as a built-in iOS system font — no embedding needed.
    enum Font {
        static func display() -> SwiftUI.Font { charter(size: 32, weight: .semibold) }
        static func headline() -> SwiftUI.Font { charter(size: 27, weight: .regular) }
        static func title() -> SwiftUI.Font { charter(size: 20, weight: .semibold) }
        static func body() -> SwiftUI.Font { charter(size: 17, weight: .regular) }
        static func bodySecondary() -> SwiftUI.Font { charter(size: 15, weight: .regular) }
        static func label() -> SwiftUI.Font { charter(size: 12, weight: .regular) }

        private static func charter(size: CGFloat, weight: SwiftUI.Font.Weight) -> SwiftUI.Font {
            .custom("Charter", size: size).weight(weight)
        }
    }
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
