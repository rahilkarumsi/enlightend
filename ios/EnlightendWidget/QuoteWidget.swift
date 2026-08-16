import WidgetKit
import SwiftUI

struct QuoteEntry: TimelineEntry {
    let date: Date
    let quote: String

    static let placeholder = QuoteEntry(
        date: Date(),
        quote: "The tyrant builds the cell in which God chooses to be born."
    )
}

struct QuoteProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuoteEntry { .placeholder }

    func getSnapshot(in context: Context, completion: @escaping (QuoteEntry) -> Void) {
        if context.isPreview {
            completion(.placeholder)
        } else {
            let now = Date()
            completion(QuoteEntry(date: now, quote: Quotes.forDate(now)))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteEntry>) -> Void) {
        let now = Date()
        let entry = QuoteEntry(date: now, quote: Quotes.forDate(now))
        // One quote per calendar day (see Quotes.forDate) — reload right
        // at the next local midnight so the change lands exactly on the
        // day boundary rather than at an arbitrary later refresh.
        let midnight = Calendar.current.nextDate(
            after: now, matching: DateComponents(hour: 0, minute: 0, second: 0),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(24 * 3600)
        completion(Timeline(entries: [entry], policy: .after(midnight)))
    }
}

struct QuoteWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: QuoteEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            circular
        case .accessoryRectangular:
            rectangular
        case .accessoryInline:
            inline
        case .systemSmall:
            smallHome
        default:
            mediumHome
        }
    }

    private var circular: some View {
        ZStack {
            AccessoryWidgetBackground()
            DiyaMark().padding(7)
        }
        .containerBackground(.clear, for: .widget)
        .widgetURL(URL(string: "enlightend://library"))
    }

    private var rectangular: some View {
        // The accessory-rectangular slot is only ~56-76pt tall, too
        // tight for a separate icon row above the text — the quote
        // mark sits inline instead, so all the vertical space goes to
        // the quote itself.
        HStack(alignment: .top, spacing: 4) {
            Image(systemName: "quote.opening")
                .font(.system(size: 9, weight: .semibold))
                .widgetAccentable()
            Text(entry.quote)
                .font(.system(.caption2, design: .serif))
                .lineLimit(3)
                .minimumScaleFactor(0.9)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(.clear, for: .widget)
        .widgetURL(URL(string: "enlightend://library"))
    }

    private var inline: some View {
        Label(entry.quote, systemImage: "quote.opening")
            .containerBackground(.clear, for: .widget)
            .widgetURL(URL(string: "enlightend://library"))
    }

    // Home screen sizes: full color, the app's own serif voice, and
    // enough room to let the quote breathe — the "premium reading
    // object" version of the same content the lock screen families
    // above have to compress into a glance.
    private var smallHome: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "quote.opening")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(WidgetPalette.accent)
            Spacer(minLength: 2)
            Text(entry.quote)
                .font(.system(.footnote, design: .serif))
                .foregroundStyle(WidgetPalette.textPrimary)
                .lineLimit(6)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 2)
            DiyaMark().frame(width: 16, height: 16)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(WidgetPalette.bgScreen, for: .widget)
        .widgetURL(URL(string: "enlightend://library"))
    }

    private var mediumHome: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: "quote.opening")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(WidgetPalette.accent)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 8) {
                Text(entry.quote)
                    .font(.system(.subheadline, design: .serif))
                    .foregroundStyle(WidgetPalette.textPrimary)
                    .lineLimit(4)
                    .minimumScaleFactor(0.85)
                Text("FROM THE WRITINGS")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(0.6)
                    .foregroundStyle(WidgetPalette.textMuted)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(WidgetPalette.bgScreen, for: .widget)
        .widgetURL(URL(string: "enlightend://library"))
    }
}

struct QuoteWidget: Widget {
    let kind = "QuoteWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            QuoteWidgetView(entry: entry)
        }
        .configurationDisplayName("From the Writings")
        .description("A short line from the tradition, new each day.")
        .supportedFamilies([
            .systemSmall, .systemMedium,
            .accessoryCircular, .accessoryRectangular, .accessoryInline,
        ])
    }
}
