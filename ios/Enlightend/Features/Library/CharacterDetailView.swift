import SwiftUI

// A character's page, restyled as an "illuminated genealogy page"
// rather than a technical relationship diagram: names and warm,
// hand-phrased captions ("his father", "her greatest devotee"),
// grouped softly by the kind of bond, in Fraunces — no chart boxes,
// no connecting lines. Three parts beyond the header: a quiet
// cross-epic callout (only shown when this figure genuinely appears
// in more than one epic — a deliberate "wait, I didn't know that"
// moment), the Relations section, and "Also appears in" grouped by
// epic exactly like CollectionDetailView, with unwritten stories
// shown muted rather than hidden.
struct CharacterDetailView: View {
    let characterId: String

    @State private var character: CharacterDetail?
    @State private var loadError = false

    private enum RelationViewMode: String, CaseIterable {
        case constellation = "Constellation"
        case genealogy = "Genealogy"
    }

    @State private var relationViewMode: RelationViewMode = .constellation

    private static let kindOrder: [(key: String, title: String)] = [
        ("family", "Family"),
        ("devotion", "Teachers & Devotion"),
        ("bond", "Companions & Allies"),
        ("rivalry", "Rivals & Trials"),
        ("divine", "Divine Forms"),
    ]

    private static let epicOrder = [
        "Ramayana", "Mahabharata", "Krishna", "Shiva", "Devi", "Sages & Devotees",
    ]

    private static let epicProseNames: [String: String] = [
        "Ramayana": "the Ramayana",
        "Mahabharata": "the Mahabharata",
        "Krishna": "the stories of Krishna",
        "Shiva": "the Shiva Purana",
        "Devi": "the Devi Mahatmyam",
        "Sages & Devotees": "the stories of the sages and devotees",
    ]

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            if loadError {
                errorState
            } else if let character {
                content(character)
            } else {
                loadingState
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task(id: characterId) {
            character = nil
            loadError = false
            do {
                character = try await APIClient.shared.character(id: characterId)
            } catch {
                loadError = true
            }
        }
    }

    private func content(_ character: CharacterDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                topBar
                header(character)

                if let crossEpicText = crossEpicText(for: character) {
                    crossEpicCallout(crossEpicText).padding(.top, 22)
                }

                if !relationGroups(for: character).isEmpty {
                    relationsSection(character).padding(.top, 30)
                }

                if !character.stories.isEmpty {
                    appearancesSection(character).padding(.top, 30)
                }

                let concordanceThreads = ConcordanceThread.forCharacter(id: character.id)
                if !concordanceThreads.isEmpty {
                    concordanceSection(concordanceThreads).padding(.top, 30)
                }
            }
            .padding(.top, 8)
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            BackButton()
            Text("Library")
                .font(LibraryPalette.Font.frauncesRegular(15.5))
                .foregroundStyle(LibraryPalette.textSecondary)
            Spacer()
        }
        .padding(.vertical, 16)
    }

    private func header(_ character: CharacterDetail) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if !character.aliases.isEmpty {
                Text("ALSO KNOWN AS \(character.aliases.joined(separator: ", ").uppercased())")
                    .font(LibraryPalette.Font.interSemiBold(11))
                    .tracking(0.6)
                    .foregroundStyle(LibraryPalette.accent)
            }

            Text(character.name)
                .font(LibraryPalette.Font.frauncesMedium(32))
                .foregroundStyle(LibraryPalette.textPrimary)

            Text(character.role)
                .font(LibraryPalette.Font.interRegular(13.5))
                .lineSpacing(5)
                .foregroundStyle(LibraryPalette.textSecondary)
                .padding(.top, 2)

            (
                Text("Dharma  ")
                    .font(LibraryPalette.Font.interSemiBold(12.5))
                    .foregroundStyle(LibraryPalette.textPrimary)
                + Text(character.dharma)
                    .font(LibraryPalette.Font.interRegular(12.5))
                    .foregroundStyle(LibraryPalette.textSecondary)
            )
            .lineSpacing(4)
            .padding(12)
            .background(LibraryPalette.bgCardRaised)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairline, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.top, 8)

            Text(character.bio)
                .font(LibraryPalette.Font.interRegular(14))
                .lineSpacing(7)
                .foregroundStyle(LibraryPalette.textSecondary)
                .padding(.top, 10)
        }
        .padding(.bottom, 4)
    }

    // MARK: - Cross-epic callout

    private func crossEpicText(for character: CharacterDetail) -> String? {
        let present = Set(character.stories.map(\.epic))
        let ordered = Self.epicOrder.filter { present.contains($0) }
        guard ordered.count > 1 else { return nil }
        let names = ordered.map { Self.epicProseNames[$0] ?? $0 }
        return "\(character.name) does not stay inside one telling; this name is carried across \(naturalList(names))."
    }

    private func naturalList(_ items: [String]) -> String {
        switch items.count {
        case 0: return ""
        case 1: return items[0]
        case 2: return "\(items[0]) and \(items[1])"
        default: return items.dropLast().joined(separator: ", ") + ", and " + items.last!
        }
    }

    private func crossEpicCallout(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            DiyaFlame()
                .fill(LibraryPalette.textMuted)
                .frame(width: 12, height: 12)
                .padding(.top, 4)

            Text(text)
                .font(LibraryPalette.Font.frauncesMediumItalic(14))
                .foregroundStyle(LibraryPalette.textPrimary)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(LibraryPalette.bgCard)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairline, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Relations

    private struct RelationGroup: Identifiable {
        var id: String { title }
        let title: String
        let relations: [RelatedCharacter]
    }

    private func relationGroups(for character: CharacterDetail) -> [RelationGroup] {
        var byKind: [String: [RelatedCharacter]] = [:]
        for rel in character.relatedCharacters {
            byKind[rel.kind, default: []].append(rel)
        }
        return Self.kindOrder.compactMap { key, title in
            guard let items = byKind[key], !items.isEmpty else { return nil }
            return RelationGroup(title: title, relations: items)
        }
    }

    private func relationsSection(_ character: CharacterDetail) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center) {
                sectionLabel("Relations")
                Spacer()

                HStack(spacing: 2) {
                    ForEach(RelationViewMode.allCases, id: \.self) { mode in
                        let isSelected = relationViewMode == mode
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                relationViewMode = mode
                            }
                        } label: {
                            Text(mode.rawValue)
                                .font(LibraryPalette.Font.interSemiBold(11))
                                .foregroundStyle(isSelected ? LibraryPalette.accent : LibraryPalette.textMuted)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(isSelected ? LibraryPalette.accent.opacity(0.12) : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(3)
                .background(LibraryPalette.bgCardRaised)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(LibraryPalette.hairline, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            if relationViewMode == .constellation {
                LineageConstellationView(character: character)
            } else {
                ForEach(relationGroups(for: character)) { group in
                    relationBlock(group)
                }
            }
        }
    }

    private func relationBlock(_ group: RelationGroup) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(group.title.uppercased())
                .font(LibraryPalette.Font.interSemiBold(11))
                .tracking(1.0)
                .foregroundStyle(LibraryPalette.textMuted)
                .padding(.horizontal, 2)

            VStack(spacing: 0) {
                ForEach(Array(group.relations.enumerated()), id: \.element.id) { index, rel in
                    RelationRow(relation: rel)
                    if index < group.relations.count - 1 {
                        Divider().overlay(LibraryPalette.hairline)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairline, lineWidth: 1))
        }
    }

    // MARK: - Also appears in

    private struct EpicGroup: Identifiable {
        var id: String { epic }
        let epic: String
        let stories: [CharacterStoryAppearance]
    }

    private func epicGroups(for character: CharacterDetail) -> [EpicGroup] {
        var byEpic: [String: [CharacterStoryAppearance]] = [:]
        for story in character.stories {
            byEpic[story.epic, default: []].append(story)
        }
        var order = Self.epicOrder.filter { byEpic[$0] != nil }
        for epic in byEpic.keys where !order.contains(epic) { order.append(epic) }
        return order.map { EpicGroup(epic: $0, stories: byEpic[$0] ?? []) }
    }

    private func appearancesSection(_ character: CharacterDetail) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            sectionLabel("Also appears in")
            ForEach(epicGroups(for: character)) { group in
                epicBlock(group)
            }
        }
    }

    private func epicBlock(_ group: EpicGroup) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .lastTextBaseline) {
                Text(group.epic)
                    .font(LibraryPalette.Font.frauncesMedium(17))
                    .foregroundStyle(LibraryPalette.textPrimary)
                Spacer()
                let written = group.stories.filter { $0.contentStatus != .planned }.count
                Text("\(written) of \(group.stories.count)")
                    .font(LibraryPalette.Font.interRegular(11.5))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
            .padding(.horizontal, 2)

            VStack(spacing: 0) {
                ForEach(Array(group.stories.enumerated()), id: \.element.id) { index, story in
                    AppearanceRow(story: story)
                    if index < group.stories.count - 1 {
                        Divider().overlay(LibraryPalette.hairline)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairline, lineWidth: 1))
        }
    }

    private func concordanceSection(_ threads: [ConcordanceThread]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionLabel("Scriptural Concordance")
            ForEach(threads) { thread in
                ConcordanceThreadView(thread: thread)
            }
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(LibraryPalette.Font.interSemiBold(12))
            .tracking(0.4)
            .foregroundStyle(LibraryPalette.textMuted)
    }

    private var loadingState: some View {
        VStack {
            ProgressView().tint(LibraryPalette.accent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var errorState: some View {
        VStack(spacing: 10) {
            BackButton().padding(.bottom, 8)
            Text("Character not found.")
                .font(LibraryPalette.Font.interRegular(14))
                .foregroundStyle(LibraryPalette.textSecondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
    }
}

private struct RelationRow: View {
    let relation: RelatedCharacter

    var body: some View {
        NavigationLink(value: LibraryRoute.character(id: relation.id)) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(relation.name)
                        .font(LibraryPalette.Font.frauncesMedium(16))
                        .foregroundStyle(LibraryPalette.textPrimary)
                    Text(relation.label)
                        .font(LibraryPalette.Font.frauncesMediumItalic(13))
                        .foregroundStyle(LibraryPalette.textSecondary)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LibraryPalette.textMuted)
                    .padding(.top, 3)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .background(LibraryPalette.bgCard)
        }
        .buttonStyle(.plain)
    }
}

private struct AppearanceRow: View {
    let story: CharacterStoryAppearance

    private var isPlanned: Bool { story.contentStatus == .planned }

    var body: some View {
        Group {
            if isPlanned {
                rowContent
            } else {
                NavigationLink(value: LibraryRoute.story(id: story.id)) { rowContent }
                    .buttonStyle(.plain)
            }
        }
    }

    private var rowContent: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(story.title)
                    .font(LibraryPalette.Font.frauncesMedium(14.5))
                    .foregroundStyle(isPlanned ? LibraryPalette.textMuted : LibraryPalette.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text(story.section)
                    .font(LibraryPalette.Font.interRegular(11.5))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
            Spacer(minLength: 0)
            if isPlanned {
                Text("Coming soon")
                    .font(LibraryPalette.Font.interRegular(11))
                    .foregroundStyle(LibraryPalette.textMuted)
            } else {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LibraryPalette.textSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background(LibraryPalette.bgCard)
        .opacity(isPlanned ? 0.65 : 1)
    }
}

private struct BackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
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
    }
}
