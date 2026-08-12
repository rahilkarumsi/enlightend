import SwiftUI

// The screen "See the rest of the stories" / "Continue exploring"
// opens: real data throughout — every story in the tapped epic
// (already fetched by LibraryHubView, filtered here rather than
// re-fetched), grouped by its actual section/kanda in catalog order,
// each row showing its real read state. Matches a user-provided HTML
// mockup exactly (palette, Fraunces/Inter, the per-story dot meter,
// the bordered story-list groups).
//
// Tapping a written story pushes LibraryRoute.story onto the shared
// nav stack; only genuinely unwritten ("planned") stories are locked.
struct CollectionDetailView: View {
    let epic: String
    let allStories: [Story]

    @Environment(\.dismiss) private var dismiss

    private static let epicDescriptions: [String: String] = [
        "Ramayana": "Ram's fourteen years in exile, the abduction of Sita, and the war fought to bring her home — the story that shaped how an entire civilization understands duty, loyalty, and love.",
        "Mahabharata": "The rivalry between the Pandavas and Kauravas, the Bhagavad Gita, and the war at Kurukshetra that decided the fate of dharma itself.",
        "Krishna": "From a mischievous, butter-stealing child in Vrindavan to the charioteer who delivers the Gita — the many lives of Vishnu's most beloved avatar.",
        "Shiva": "The ascetic on the mountain and the husband, father, and destroyer who cannot stay apart from the world for long — stories of the god who contains every contradiction.",
        "Devi": "The goddess as warrior, mother, and the fierce power beneath every other god's own strength — told across her many names and her many forms.",
        "Sages & Devotees": "The rishis, saints, and devotees who carried this whole tradition forward — through teaching, through devotion, and sometimes through defiance.",
    ]

    private var epicStories: [Story] {
        allStories.filter { $0.epic == epic }
    }

    private var written: Int { epicStories.filter { $0.contentStatus != .planned }.count }
    private var total: Int { epicStories.count }

    private struct KandaGroup: Identifiable {
        var id: String { name }
        let name: String
        let stories: [Story]
        var written: Int { stories.filter { $0.contentStatus != .planned }.count }
    }

    private var kandas: [KandaGroup] {
        var order: [String] = []
        var bySection: [String: [Story]] = [:]
        for story in epicStories {
            if bySection[story.section] == nil {
                bySection[story.section] = []
                order.append(story.section)
            }
            bySection[story.section]!.append(story)
        }
        return order.map { KandaGroup(name: $0, stories: bySection[$0] ?? []) }
    }

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                    hero
                    overviewRow.padding(.bottom, 26)

                    ForEach(kandas) { group in
                        kandaBlock(group).padding(.bottom, 28)
                    }
                }
                .padding(.top, 8)
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            Button { dismiss() } label: {
                Circle()
                    .fill(LibraryPalette.bgCardRaised)
                    .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "chevron.left")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(LibraryPalette.textPrimary)
                    )
            }
            Text("Library")
                .font(LibraryPalette.Font.frauncesRegular(15.5))
                .foregroundStyle(LibraryPalette.textSecondary)
            Spacer()
        }
        .padding(.vertical, 16)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(epic)
                .font(LibraryPalette.Font.frauncesMedium(34))
                .foregroundStyle(LibraryPalette.textPrimary)
            Text(Self.epicDescriptions[epic] ?? "")
                .font(LibraryPalette.Font.interRegular(13.5))
                .lineSpacing(6)
                .foregroundStyle(LibraryPalette.textSecondary)
        }
        .padding(.bottom, 16)
    }

    private var overviewRow: some View {
        HStack(spacing: 10) {
            FlowLayout(spacing: 4) {
                ForEach(epicStories) { story in
                    Circle()
                        .fill(story.contentStatus != .planned ? LibraryPalette.lampLit : LibraryPalette.lampUnlit)
                        .frame(width: 6, height: 6)
                }
            }
            Text("\(written) of \(total)")
                .font(LibraryPalette.Font.interRegular(12))
                .foregroundStyle(LibraryPalette.textMuted)
                .fixedSize()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(LibraryPalette.bgCardRaised)
        .overlay(
            RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func kandaBlock(_ group: KandaGroup) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .lastTextBaseline) {
                Text(group.name)
                    .font(LibraryPalette.Font.frauncesMedium(17))
                    .foregroundStyle(LibraryPalette.textPrimary)
                Spacer()
                Text("\(group.written) of \(group.stories.count)")
                    .font(LibraryPalette.Font.interRegular(11.5))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
            .padding(.horizontal, 2)

            VStack(spacing: 0) {
                ForEach(Array(group.stories.enumerated()), id: \.element.id) { index, story in
                    StoryRow(story: story)
                    if index < group.stories.count - 1 {
                        Divider().overlay(LibraryPalette.hairline)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairline, lineWidth: 1)
            )
        }
    }
}

private enum StoryReadState {
    case read, current, unread, locked
}

private struct StoryRow: View {
    let story: Story

    private var state: StoryReadState {
        if story.contentStatus == .planned { return .locked }
        let p = story.progress
        let finished = p.totalChapters > 0 && p.completedChapters >= p.totalChapters
        if finished { return .read }
        if p.openedChapters > 0 { return .current }
        return .unread
    }

    var body: some View {
        NavigationLink(value: LibraryRoute.story(id: story.id)) {
            HStack(spacing: 12) {
                marker
                VStack(alignment: .leading, spacing: 1) {
                    Text(story.title)
                        .font(LibraryPalette.Font.frauncesMedium(14.5))
                        .foregroundStyle(state == .locked ? LibraryPalette.textMuted : LibraryPalette.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    if let sub = subLabel {
                        Text(sub)
                            .font(LibraryPalette.Font.interRegular(11.5))
                            .foregroundStyle(LibraryPalette.textMuted)
                    }
                }
                Spacer(minLength: 0)
                if state == .current {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(LibraryPalette.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(state == .current ? LibraryPalette.bgCardRaised : LibraryPalette.bgCard)
        }
        .buttonStyle(.plain)
        .disabled(state == .locked)
        .opacity(state == .locked ? 0.6 : 1)
    }

    private var subLabel: String? {
        switch state {
        case .read: return "Read"
        case .current: return "In progress"
        case .unread, .locked: return nil
        }
    }

    private var marker: some View {
        Group {
            switch state {
            case .read:
                Circle().fill(LibraryPalette.accent)
            case .current:
                Circle().strokeBorder(LibraryPalette.accent, lineWidth: 1.3)
            case .unread, .locked:
                Circle().strokeBorder(LibraryPalette.hairlineStrong, lineWidth: 1.3)
            }
        }
        .frame(width: 18, height: 18)
    }
}
