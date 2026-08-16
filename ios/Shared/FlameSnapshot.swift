import Foundation

// Same channel as ContinueReadingSnapshot: the widget extension can't
// call GET /api/flame itself (no session cookie), so the main app
// snapshots the last-fetched intensity into the App Group's shared
// UserDefaults whenever it loads it (see LibraryHubView.load()), and
// the flame widget just reads the last snapshot on its own schedule.
struct FlameSnapshot: Codable, Equatable {
    let intensity: Double
}

extension SharedStore {
    private static let flameKey = "flameSnapshot"

    static func saveFlame(_ snapshot: FlameSnapshot) {
        guard let defaults = UserDefaults(suiteName: appGroupID) else { return }
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: flameKey)
    }

    static func loadFlame() -> FlameSnapshot? {
        guard let defaults = UserDefaults(suiteName: appGroupID),
              let data = defaults.data(forKey: flameKey)
        else { return nil }
        return try? JSONDecoder().decode(FlameSnapshot.self, from: data)
    }
}
