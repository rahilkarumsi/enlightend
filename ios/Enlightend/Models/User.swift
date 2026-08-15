import Foundation

// Named AppTheme (not Theme) to avoid colliding with the Theme enum
// in Design/Theme.swift, which namespaces the design tokens.
enum AppTheme: String, Codable {
    case light
    case dark
}

struct User: Codable, Equatable {
    let id: String
    let email: String
    let displayName: String
    let avatar: String
    let theme: AppTheme
    let createdAt: String
}

struct MeResponse: Codable {
    let user: User
}
