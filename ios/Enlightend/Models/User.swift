import Foundation

// Named AppTheme (not Theme) to avoid colliding with the Theme enum
// in Design/Theme.swift, which namespaces the design tokens.
enum AppTheme: String, Codable {
    case light
    case dark
}

// A per-account reading preference (synced via PATCH /auth/me, same as
// theme) scoped to the actual passage text in ChapterReaderView — not
// a system Dynamic Type setting, since "older or younger readers" may
// want a size that differs from their phone-wide accessibility setting.
enum TextSize: String, Codable, CaseIterable {
    case small
    case medium
    case large
}

struct User: Codable, Equatable {
    let id: String
    let email: String
    let displayName: String
    let avatar: String
    let theme: AppTheme
    let textSize: TextSize
    let createdAt: String
}

struct MeResponse: Codable {
    let user: User
}
