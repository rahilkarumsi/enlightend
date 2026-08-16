import WidgetKit
import SwiftUI

struct FlameEntry: TimelineEntry {
    let date: Date
    let intensity: Double?

    static let placeholder = FlameEntry(date: Date(), intensity: 0.6)
}

struct FlameProvider: TimelineProvider {
    func placeholder(in context: Context) -> FlameEntry { .placeholder }

    func getSnapshot(in context: Context, completion: @escaping (FlameEntry) -> Void) {
        if context.isPreview {
            completion(.placeholder)
        } else {
            completion(FlameEntry(date: Date(), intensity: SharedStore.loadFlame()?.intensity))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FlameEntry>) -> Void) {
        let entry = FlameEntry(date: Date(), intensity: SharedStore.loadFlame()?.intensity)
        // Same safety-net cadence as ContinueReadingWidget: the app
        // reloads this kind's timeline directly whenever it fetches a
        // fresh intensity (see LibraryHubView.load()), so this is a
        // fallback, not the primary update path.
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 6, to: Date())
            ?? Date().addingTimeInterval(6 * 3600)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct EngagementFlameWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: FlameEntry

    // A visible sliver even at zero, same reasoning as the in-app
    // EngagementFlame component never rendering as literally nothing —
    // a brand-new reader's flame is small, not invisible.
    private var t: Double { max(0.05, min(1, entry.intensity ?? 0)) }

    var body: some View {
        switch family {
        case .accessoryRectangular:
            rectangular
        case .accessoryInline:
            inline
        case .systemSmall:
            smallHome
        default:
            circular
        }
    }

    // No number is ever shown here, on any size — the flame itself
    // (or, on the lock screen, how much of the ring it fills) is the
    // entire signal, matching src/components/EngagementFlame.tsx and
    // the server's own comment on why this stays a bare 0..1 with no
    // exposed count: PRODUCT.md rules out a gamified habit-tracker
    // dashboard, so nothing here should read as a stat.
    private var circular: some View {
        Gauge(value: t) {
            Image(systemName: "flame.fill")
        } currentValueLabel: {
            DiyaMark().padding(4)
        }
        .gaugeStyle(.accessoryCircularCapacity)
        .containerBackground(.clear, for: .widget)
        .widgetURL(URL(string: "enlightend://journey"))
    }

    private var rectangular: some View {
        HStack(spacing: 8) {
            ZStack {
                AccessoryWidgetBackground()
                DiyaMark().padding(6)
            }
            .frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text("Your flame")
                    .font(.system(.footnote, design: .serif, weight: .semibold))
                Text("Kept alight by reading")
                    .font(.system(size: 10))
                    .opacity(0.7)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(.clear, for: .widget)
        .widgetURL(URL(string: "enlightend://journey"))
    }

    private var inline: some View {
        Label("Your flame", systemImage: "flame.fill")
            .containerBackground(.clear, for: .widget)
            .widgetURL(URL(string: "enlightend://journey"))
    }

    private var smallHome: some View {
        VStack(spacing: 10) {
            Spacer(minLength: 0)
            ZStack {
                Circle()
                    .stroke(WidgetPalette.hairline, lineWidth: 3)
                Circle()
                    .trim(from: 0, to: t)
                    .stroke(WidgetPalette.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                DiyaMark().padding(18)
            }
            .frame(width: 76, height: 76)
            Spacer(minLength: 0)
            Text("Your flame")
                .font(.system(.footnote, design: .serif, weight: .semibold))
                .foregroundStyle(WidgetPalette.textPrimary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(WidgetPalette.bgScreen, for: .widget)
        .widgetURL(URL(string: "enlightend://journey"))
    }
}

struct EngagementFlameWidget: Widget {
    let kind = "EngagementFlameWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: FlameProvider()) { entry in
            EngagementFlameWidgetView(entry: entry)
        }
        .configurationDisplayName("Your Flame")
        .description("A quiet glance at the flame that grows with your reading.")
        .supportedFamilies([
            .systemSmall,
            .accessoryCircular, .accessoryRectangular, .accessoryInline,
        ])
    }
}
