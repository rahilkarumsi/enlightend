import WidgetKit
import SwiftUI

// A standalone, minimal palette rather than importing the main app's
// Design folder: widget extensions compile as their own module/process,
// and duplicating a handful of hex constants here is simpler and more
// robust than trying to share Theme.swift/LibraryPalette.swift across
// targets. Values match LibraryPalette exactly.
enum WidgetPalette {
    static let bgScreen = Color(hex: 0x1C140F)
    static let hairline = Color(hex: 0xF3E8D8, alpha: 0.14)
    static let textPrimary = Color(hex: 0xF3E8D8)
    static let textSecondary = Color(hex: 0xB7A489)
    static let textMuted = Color(hex: 0x8A7A65)
    static let accent = Color(hex: 0xE0932E)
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

// Same two paths as the app icon / web BrandMark / iOS DiyaIcon — a
// small, deliberately duplicated copy (this target can't reach into the
// main app's LibraryHubView.swift where the original lives).
private struct DiyaFlame: Shape {
    func path(in rect: CGRect) -> Path {
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: x / 24 * rect.width, y: y / 24 * rect.height)
        }
        var path = Path()
        path.move(to: pt(12, 3))
        path.addCurve(to: pt(10, 9), control1: pt(12, 6), control2: pt(10, 6.5))
        path.addCurve(to: pt(12, 11), control1: pt(10, 10.5), control2: pt(10.9, 11))
        path.addCurve(to: pt(14, 9), control1: pt(13.1, 11), control2: pt(14, 10.5))
        path.addCurve(to: pt(12, 3), control1: pt(14, 6.5), control2: pt(12, 6))
        path.closeSubpath()
        return path
    }
}

private struct DiyaBowl: Shape {
    func path(in rect: CGRect) -> Path {
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: x / 24 * rect.width, y: y / 24 * rect.height)
        }
        var path = Path()
        path.move(to: pt(4, 15))
        path.addCurve(to: pt(12, 12.5), control1: pt(4, 13), control2: pt(7, 12.5))
        path.addCurve(to: pt(20, 15), control1: pt(17, 12.5), control2: pt(20, 13))
        path.addCurve(to: pt(12, 19.5), control1: pt(20, 17.5), control2: pt(16.5, 19.5))
        path.addCurve(to: pt(4, 15), control1: pt(7.5, 19.5), control2: pt(4, 17.5))
        path.closeSubpath()
        return path
    }
}

private struct DiyaMark: View {
    var body: some View {
        ZStack {
            DiyaBowl().stroke(WidgetPalette.accent, lineWidth: 1.3)
            DiyaFlame().fill(WidgetPalette.accent)
        }
    }
}

struct ContinueReadingEntry: TimelineEntry {
    let date: Date
    let snapshot: ContinueReadingSnapshot?

    static let placeholder = ContinueReadingEntry(
        date: Date(),
        snapshot: ContinueReadingSnapshot(
            storyTitle: "Hanuman's Leap to Lanka",
            epic: "Ramayana",
            section: "Sundara Kanda",
            completedChapters: 1,
            totalChapters: 3,
            deepLinkKind: "chapter",
            deepLinkId: ""
        )
    )
}

struct ContinueReadingProvider: TimelineProvider {
    func placeholder(in context: Context) -> ContinueReadingEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (ContinueReadingEntry) -> Void) {
        if context.isPreview {
            completion(.placeholder)
        } else {
            completion(ContinueReadingEntry(date: Date(), snapshot: SharedStore.loadContinueReading()))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ContinueReadingEntry>) -> Void) {
        let entry = ContinueReadingEntry(date: Date(), snapshot: SharedStore.loadContinueReading())
        // The app itself calls WidgetCenter.reloadTimelines whenever the
        // snapshot actually changes (see LibraryHubView), so this policy
        // is just a safety net against a missed reload, not the primary
        // update mechanism — no need to poll aggressively.
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 6, to: Date())
            ?? Date().addingTimeInterval(6 * 3600)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct ContinueReadingWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ContinueReadingEntry

    var body: some View {
        if let snapshot = entry.snapshot {
            Group {
                if family == .systemSmall {
                    smallContent(snapshot)
                } else {
                    mediumContent(snapshot)
                }
            }
            .widgetURL(URL(string: "enlightend://\(snapshot.deepLinkKind)/\(snapshot.deepLinkId)"))
        } else {
            emptyState
        }
    }

    private func smallContent(_ snapshot: ContinueReadingSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            kicker
            Spacer(minLength: 4)
            Text(snapshot.storyTitle)
                .font(.system(.subheadline, design: .serif, weight: .semibold))
                .foregroundStyle(WidgetPalette.textPrimary)
                .lineLimit(3)
            Text(snapshot.epic)
                .font(.system(size: 10.5))
                .foregroundStyle(WidgetPalette.textMuted)
            progressBar(snapshot)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(WidgetPalette.bgScreen, for: .widget)
    }

    private func mediumContent(_ snapshot: ContinueReadingSnapshot) -> some View {
        HStack(alignment: .top, spacing: 14) {
            DiyaMark().frame(width: 26, height: 26).padding(.top, 2)
            VStack(alignment: .leading, spacing: 6) {
                kicker
                Text(snapshot.storyTitle)
                    .font(.system(.subheadline, design: .serif, weight: .semibold))
                    .foregroundStyle(WidgetPalette.textPrimary)
                    .lineLimit(2)
                Text("\(snapshot.epic) · \(snapshot.section)")
                    .font(.system(size: 11))
                    .foregroundStyle(WidgetPalette.textMuted)
                progressBar(snapshot)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(WidgetPalette.bgScreen, for: .widget)
    }

    private var kicker: some View {
        Text("CONTINUE READING")
            .font(.system(size: 9, weight: .semibold))
            .tracking(0.6)
            .foregroundStyle(WidgetPalette.accent)
    }

    private func progressBar(_ snapshot: ContinueReadingSnapshot) -> some View {
        let fraction = snapshot.totalChapters > 0
            ? Double(snapshot.completedChapters) / Double(snapshot.totalChapters)
            : 0
        return VStack(alignment: .leading, spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(WidgetPalette.hairline).frame(height: 4)
                    Capsule().fill(WidgetPalette.accent).frame(width: max(4, geo.size.width * fraction), height: 4)
                }
            }
            .frame(height: 4)
            Text("\(snapshot.completedChapters) of \(snapshot.totalChapters) chapters")
                .font(.system(size: 9.5))
                .foregroundStyle(WidgetPalette.textMuted)
        }
        .padding(.top, 2)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            DiyaMark().frame(width: 20, height: 20)
            Spacer(minLength: 4)
            Text("Nothing in progress")
                .font(.system(.subheadline, design: .serif, weight: .semibold))
                .foregroundStyle(WidgetPalette.textPrimary)
            Text("Open enlightend to begin a story.")
                .font(.system(size: 10.5))
                .foregroundStyle(WidgetPalette.textMuted)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(WidgetPalette.bgScreen, for: .widget)
        .widgetURL(URL(string: "enlightend://library"))
    }
}

struct ContinueReadingWidget: Widget {
    let kind = "ContinueReadingWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ContinueReadingProvider()) { entry in
            ContinueReadingWidgetView(entry: entry)
        }
        .configurationDisplayName("Continue Reading")
        .description("Jump back into the story you left off.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
