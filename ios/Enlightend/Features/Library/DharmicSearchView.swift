import SwiftUI

public struct DharmicSearchView: View {
    let stories: [Story]
    let onSelectRoute: (LibraryRoute) -> Void
    let onSelectGlossary: (GlossaryEntry) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var selectedFacet: Facet = .all
    @State private var characters: [CharacterRef] = []

    private enum Facet: String, CaseIterable {
        case all = "All"
        case stories = "Stories"
        case characters = "Characters"
        case concepts = "Concepts"
    }

    public init(
        stories: [Story],
        onSelectRoute: @escaping (LibraryRoute) -> Void,
        onSelectGlossary: @escaping (GlossaryEntry) -> Void
    ) {
        self.stories = stories
        self.onSelectRoute = onSelectRoute
        self.onSelectGlossary = onSelectGlossary
    }

    public var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // Top Search Bar
                HStack(spacing: 12) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(LibraryPalette.textSecondary)
                    }
                    .buttonStyle(.plain)

                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(LibraryPalette.textMuted)

                        TextField("Search stories, characters, concepts…", text: $query)
                            .font(LibraryPalette.Font.interRegular(14.5))
                            .foregroundStyle(LibraryPalette.textPrimary)
                            .tint(LibraryPalette.accent)

                        if !query.isEmpty {
                            Button { query = "" } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(LibraryPalette.textMuted)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(LibraryPalette.bgCardRaised)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 12)

                // Facet Pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Facet.allCases, id: \.self) { facet in
                            let isSelected = selectedFacet == facet
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                selectedFacet = facet
                            } label: {
                                Text(facet.rawValue)
                                    .font(LibraryPalette.Font.interSemiBold(11.5))
                                    .foregroundStyle(isSelected ? LibraryPalette.accent : LibraryPalette.textMuted)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(isSelected ? LibraryPalette.accent.opacity(0.12) : LibraryPalette.bgCard)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(isSelected ? LibraryPalette.accent : LibraryPalette.hairline, lineWidth: 1)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                }

                Divider().overlay(LibraryPalette.hairline)

                // Results
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            emptyPrompt
                        } else if matchedStories.isEmpty && matchedCharacters.isEmpty && matchedConcepts.isEmpty {
                            noResults
                        } else {
                            if !matchedStories.isEmpty && (selectedFacet == .all || selectedFacet == .stories) {
                                sectionHeader("STORIES")
                                ForEach(matchedStories.prefix(6)) { story in
                                    storyRow(story)
                                }
                            }

                            if !matchedCharacters.isEmpty && (selectedFacet == .all || selectedFacet == .characters) {
                                sectionHeader("CHARACTERS").padding(.top, 10)
                                ForEach(matchedCharacters.prefix(5), id: \.id) { char in
                                    characterRow(char)
                                }
                            }

                            if !matchedConcepts.isEmpty && (selectedFacet == .all || selectedFacet == .concepts) {
                                sectionHeader("DHARMIC CONCEPTS").padding(.top, 10)
                                ForEach(matchedConcepts.prefix(4)) { entry in
                                    conceptRow(entry)
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            if let chars = try? await APIClient.shared.characters() {
                characters = chars.map { CharacterRef(id: $0.id, name: $0.name, aliases: $0.aliases) }
            }
        }
    }

    private var q: String { query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }

    private var matchedStories: [Story] {
        guard !q.isEmpty else { return [] }
        return stories.filter {
            $0.title.lowercased().contains(q) ||
            $0.epic.lowercased().contains(q) ||
            $0.section.lowercased().contains(q) ||
            $0.description.lowercased().contains(q)
        }
    }

    private var matchedCharacters: [CharacterRef] {
        guard !q.isEmpty else { return [] }
        return characters.filter {
            $0.name.lowercased().contains(q) ||
            $0.aliases.some { $0.lowercased().contains(q) }
        }
    }

    private var matchedConcepts: [GlossaryEntry] {
        guard !q.isEmpty else { return [] }
        return DharmicGlossary.allTerms.filter {
            $0.term.lowercased().contains(q) ||
            $0.sanskrit.contains(q) ||
            $0.definition.lowercased().contains(q) ||
            $0.aliases.contains { $0.lowercased().contains(q) }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(LibraryPalette.Font.interSemiBold(11))
            .tracking(1.0)
            .foregroundStyle(LibraryPalette.textMuted)
            .padding(.bottom, 2)
    }

    private func storyRow(_ story: Story) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            dismiss()
            onSelectRoute(.story(id: story.id))
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(story.title)
                        .font(LibraryPalette.Font.frauncesMedium(16))
                        .foregroundStyle(LibraryPalette.textPrimary)
                    Text("\(story.epic) · \(story.section)")
                        .font(LibraryPalette.Font.interRegular(12))
                        .foregroundStyle(LibraryPalette.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
            .padding(12)
            .background(LibraryPalette.bgCard)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairline, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private func characterRow(_ char: CharacterRef) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            dismiss()
            onSelectRoute(.character(id: char.id))
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(char.name)
                        .font(LibraryPalette.Font.frauncesMedium(16))
                        .foregroundStyle(LibraryPalette.textPrimary)
                    if !char.aliases.isEmpty {
                        Text("Also known as \(char.aliases.joined(separator: ", "))")
                            .font(LibraryPalette.Font.frauncesMediumItalic(12))
                            .foregroundStyle(LibraryPalette.textSecondary)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
            .padding(12)
            .background(LibraryPalette.bgCard)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairline, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private func conceptRow(_ entry: GlossaryEntry) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            dismiss()
            onSelectGlossary(entry)
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(entry.term)
                            .font(LibraryPalette.Font.frauncesMedium(16))
                            .foregroundStyle(LibraryPalette.textPrimary)
                        Text(entry.sanskrit)
                            .font(LibraryPalette.Font.frauncesRegular(14))
                            .foregroundStyle(LibraryPalette.accent)
                    }
                    Text(entry.definition)
                        .font(LibraryPalette.Font.interRegular(12))
                        .foregroundStyle(LibraryPalette.textSecondary)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "sparkle")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LibraryPalette.accent)
            }
            .padding(12)
            .background(LibraryPalette.bgCard)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairline, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private var emptyPrompt: some View {
        VStack(spacing: 8) {
            Text("Search across 503 sacred stories, characters, and dharmic concepts.")
                .font(LibraryPalette.Font.interRegular(13.5))
                .foregroundStyle(LibraryPalette.textMuted)
                .multilineTextAlignment(.center)
                .padding(.top, 24)
        }
        .frame(maxWidth: .infinity)
    }

    private var noResults: some View {
        VStack(spacing: 8) {
            Text("No results for \"\(query)\".")
                .font(LibraryPalette.Font.interRegular(14))
                .foregroundStyle(LibraryPalette.textSecondary)
                .padding(.top, 24)
        }
        .frame(maxWidth: .infinity)
    }
}
