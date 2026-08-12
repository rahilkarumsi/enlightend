import Foundation

// The only channel between the main app and the widget extension: the
// two run as separate processes with no shared Swift runtime, and the
// widget can't carry the reader's session cookie to make its own API
// calls, so the main app snapshots the "continue reading" state into
// the App Group's shared UserDefaults every time it changes, and the
// widget just reads the last snapshot on its own timeline schedule.
struct ContinueReadingSnapshot: Codable, Equatable {
    let storyTitle: String
    let epic: String
    let section: String
    let completedChapters: Int
    let totalChapters: Int
    /// Either "chapter" or "story" — mirrors LibraryHubView's own
    /// continueCard fallback (deep link to the last-read chapter when
    /// known, otherwise to the story itself).
    let deepLinkKind: String
    let deepLinkId: String
}

enum SharedStore {
    static let appGroupID = "group.com.enlightend.app"
    private static let continueReadingKey = "continueReadingSnapshot"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    static func saveContinueReading(_ snapshot: ContinueReadingSnapshot?) {
        guard let defaults else { return }
        guard let snapshot else {
            defaults.removeObject(forKey: continueReadingKey)
            return
        }
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: continueReadingKey)
    }

    static func loadContinueReading() -> ContinueReadingSnapshot? {
        guard let defaults, let data = defaults.data(forKey: continueReadingKey) else { return nil }
        return try? JSONDecoder().decode(ContinueReadingSnapshot.self, from: data)
    }
}
