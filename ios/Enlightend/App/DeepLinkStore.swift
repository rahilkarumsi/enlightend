import Foundation

// Bridges a widget tap (enlightend://chapter/<id>, enlightend://story/<id>,
// or enlightend://library) down to LibraryHubView's own navPath, which
// isn't reachable directly from RootView/onOpenURL since it's private
// @State scoped to that view. LibraryHubView reads and clears
// `pendingRoute` both on appear (cold launch via widget) and on change
// (already running, widget tapped) — see its own onOpenURL wiring.
@MainActor
final class DeepLinkStore: ObservableObject {
    @Published var pendingRoute: LibraryRoute?

    func handle(_ url: URL) {
        guard url.scheme == "enlightend" else { return }
        let id = url.lastPathComponent
        switch url.host {
        case "chapter":
            if !id.isEmpty && id != "chapter" {
                pendingRoute = .chapter(id: id)
            }
        case "story":
            if !id.isEmpty && id != "story" {
                pendingRoute = .story(id: id)
            }
        case "journey", "profile":
            // enlightend://journey from EngagementFlameWidget targets the reader's
            // stats and flame milestone view in ProfileView.
            pendingRoute = .profile
        case "quizzes":
            pendingRoute = .quizzes
        case "quiz":
            if !id.isEmpty && id != "quiz" {
                pendingRoute = .quiz(storyId: id)
            }
        case "character":
            if !id.isEmpty && id != "character" {
                pendingRoute = .character(id: id)
            }
        default:
            // enlightend://library (the widget's empty-state deep link) needs
            // no case of its own — leaving pendingRoute untouched opens the Hub.
            break
        }
    }
}
