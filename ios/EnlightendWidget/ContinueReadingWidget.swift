import WidgetKit
import SwiftUI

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
                switch family {
                case .systemSmall:
                    smallContent(snapshot)
                case .accessoryCircular:
                    circularContent(snapshot)
                case .accessoryRectangular:
                    rectangularContent(snapshot)
                case .accessoryInline:
                    inlineContent(snapshot)
                default:
                    mediumContent(snapshot)
                }
            }
            .widgetURL(URL(string: "enlightend://\(snapshot.deepLinkKind)/\(snapshot.deepLinkId)"))
        } else {
            emptyState
        }
    }

    private func fraction(_ snapshot: ContinueReadingSnapshot) -> Double {
        snapshot.totalChapters > 0
            ? Double(snapshot.completedChapters) / Double(snapshot.totalChapters)
            : 0
    }

    // Lock screen accessory families: no custom background (the system
    // renders these straight onto the wallpaper) and, per Apple's HIG
    // for the accessory families, minimal reliance on custom color —
    // iOS applies its own monochrome tint here regardless of what's
    // specified, so hierarchy has to come from layout and SF Symbols/
    // Gauge rather than the app's own palette.
    private func circularContent(_ snapshot: ContinueReadingSnapshot) -> some View {
        Gauge(value: fraction(snapshot)) {
            Image(systemName: "book.closed.fill")
        } currentValueLabel: {
            Text("\(Int(fraction(snapshot) * 100))")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
        }
        .gaugeStyle(.accessoryCircularCapacity)
        .containerBackground(.clear, for: .widget)
    }

    private func rectangularContent(_ snapshot: ContinueReadingSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("CONTINUE READING")
                .font(.system(size: 9, weight: .semibold))
                .tracking(0.4)
                .widgetAccentable()
            Text(snapshot.storyTitle)
                .font(.system(.subheadline, design: .serif, weight: .semibold))
                .lineLimit(2)
            Text("\(snapshot.completedChapters) of \(snapshot.totalChapters) chapters")
                .font(.system(size: 11))
                .opacity(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(.clear, for: .widget)
    }

    private func inlineContent(_ snapshot: ContinueReadingSnapshot) -> some View {
        Label(snapshot.storyTitle, systemImage: "book.closed.fill")
            .containerBackground(.clear, for: .widget)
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

    @ViewBuilder
    private var emptyState: some View {
        switch family {
        case .accessoryCircular:
            DiyaMark()
                .frame(width: 20, height: 20)
                .containerBackground(.clear, for: .widget)
                .widgetURL(URL(string: "enlightend://library"))
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("enlightend").font(.system(.subheadline, design: .serif, weight: .semibold))
                Text("Nothing in progress").font(.system(size: 11)).opacity(0.7)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .containerBackground(.clear, for: .widget)
            .widgetURL(URL(string: "enlightend://library"))
        case .accessoryInline:
            Label("Nothing in progress", systemImage: "book.closed")
                .containerBackground(.clear, for: .widget)
                .widgetURL(URL(string: "enlightend://library"))
        default:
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
}

struct ContinueReadingWidget: Widget {
    let kind = "ContinueReadingWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ContinueReadingProvider()) { entry in
            ContinueReadingWidgetView(entry: entry)
        }
        .configurationDisplayName("Continue Reading")
        .description("Jump back into the story you left off.")
        .supportedFamilies([
            .systemSmall, .systemMedium,
            .accessoryCircular, .accessoryRectangular, .accessoryInline,
        ])
    }
}
