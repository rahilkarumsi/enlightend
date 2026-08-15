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
        if url.host == "chapter", !id.isEmpty {
            pendingRoute = .chapter(id: id)
        } else if url.host == "story", !id.isEmpty {
            pendingRoute = .story(id: id)
        }
        // enlightend://library (the widget's empty-state deep link) needs
        // no case of its own — leaving pendingRoute untouched just opens
        // to whatever LibraryHubView's navPath already is, which is the
        // Hub by default.
    }
}
