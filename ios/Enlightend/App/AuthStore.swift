import Foundation
import WidgetKit

@MainActor
final class AuthStore: ObservableObject {
    enum Status: Equatable {
        case checking
        case signedOut
        case signedIn(User)
    }

    @Published private(set) var status: Status = .checking {
        didSet {
            // Kept in sync here, in one place, rather than after every
            // individual call site that assigns `status` — this fires
            // for login, signup, checkSession, and every profile update,
            // including theme changes themselves.
            if case .signedIn(let user) = status {
                LibraryPalette.isDark = user.theme == .dark
            }
        }
    }

    func checkSession() async {
        do {
            let user = try await APIClient.shared.me()
            status = .signedIn(user)
        } catch {
            status = .signedOut
        }
    }

    func login(email: String, password: String) async throws {
        let user = try await APIClient.shared.login(email: email, password: password)
        status = .signedIn(user)
    }

    func signup(email: String, password: String, displayName: String) async throws {
        let user = try await APIClient.shared.signup(email: email, password: password, displayName: displayName)
        status = .signedIn(user)
    }

    func logout() async {
        try? await APIClient.shared.logout()
        status = .signedOut
        // The Continue Reading widget shouldn't keep showing a signed-out
        // device's previous reader's progress on the home screen.
        SharedStore.saveContinueReading(nil)
        WidgetCenter.shared.reloadTimelines(ofKind: "ContinueReadingWidget")
    }

    func updateDisplayName(_ displayName: String) async throws {
        let user = try await APIClient.shared.updateDisplayName(displayName)
        status = .signedIn(user)
    }

    func updateAvatar(_ avatar: String) async throws {
        let user = try await APIClient.shared.updateAvatar(avatar)
        status = .signedIn(user)
    }

    func updateTextSize(_ textSize: TextSize) async throws {
        let user = try await APIClient.shared.updateTextSize(textSize)
        status = .signedIn(user)
    }

    func updateProfile(theme: AppTheme) async throws {
        let user = try await APIClient.shared.updateProfile(theme: theme)
        status = .signedIn(user)
    }

    func changePassword(current: String, new: String) async throws {
        try await APIClient.shared.changePassword(current: current, new: new)
    }
}