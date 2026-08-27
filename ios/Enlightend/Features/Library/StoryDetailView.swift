import SwiftUI

// Native counterpart to src/pages/StoryDetail.tsx: same structure and
// behavior (breadcrumb, epic·section kicker, title, source attribution,
// description, optional review-flag note, Begin/Continue Reading CTA,
// planned-notice or chapter list with read-state markers, character
// chips), restyled in LibraryPalette/Fraunces+Inter to match the rest
// of the native Library feature rather than the web app's light theme.
struct StoryDetailView: View {
    let storyId: String

    @State private var story: StoryDetail?
    @State private var loadError = false

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            if loadError {
                errorState
            } else if let story {
                content(story)
            } else {
                loadingState
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task(id: storyId) {
            story = nil
            loadError = false
            do {
                story = try await APIClient.shared.story(id: storyId)
            } catch {
                loadError = true
            }
        }
    }

    private func content(_ story: StoryDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                topBar
                header(story)

                if story.contentStatus == .planned {
                    plannedNotice.padding(.top, 22)
                } else {
                    chapterSection(story).padding(.top, 30)
                }

                if !story.characters.isEmpty {
                    characterSection(story).padding(.top, 30)
                }

                let concordanceThreads = ConcordanceThread.forStory(id: story.id)
                if !concordanceThreads.isEmpty {
                    concordanceSection(concordanceThreads, storyId: story.id).padding(.top, 30)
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

    private func header(_ story: StoryDetail) -> some View {
        let started = story.progress.openedChapters > 0
        let continueChapterId = story.progress.lastReadChapterId ?? story.chapters.first?.id

        return VStack(alignment: .leading, spacing: 10) {
            Text("\(story.epic) · \(story.section)")
                .font(LibraryPalette.Font.interSemiBold(11.5))
                .tracking(0.4)
                .foregroundStyle(LibraryPalette.accent)

            Text(story.title)
                .font(LibraryPalette.Font.frauncesMedium(30))
                .foregroundStyle(LibraryPalette.textPrimary)

            Text(story.sourceAttribution)
                .font(LibraryPalette.Font.interRegular(12.5))
                .foregroundStyle(LibraryPalette.textMuted)

            Text(story.description)
                .font(LibraryPalette.Font.interRegular(14))
                .lineSpacing(6)
                .foregroundStyle(LibraryPalette.textSecondary)
                .padding(.top, 4)

            if let reviewFlag = story.reviewFlag, !reviewFlag.isEmpty {
                (
                    Text("A note on this story  ")
                        .font(LibraryPalette.Font.interSemiBold(12.5))
                        .foregroundStyle(LibraryPalette.textPrimary)
                    + Text(reviewFlag)
                        .font(LibraryPalette.Font.interRegular(12.5))
                        .foregroundStyle(LibraryPalette.textSecondary)
                )
                .lineSpacing(4)
                .padding(12)
                .background(LibraryPalette.bgCardRaised)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairline, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.top, 6)
            }

            if let continueChapterId {
                NavigationLink(value: LibraryRoute.chapter(id: continueChapterId)) {
                    Text(started ? "Continue Reading" : "Begin Reading")
                        .font(LibraryPalette.Font.interSemiBold(14.5))
                        .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 13)
                .background(LibraryPalette.accent)
                .foregroundStyle(LibraryPalette.accentTextOn)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.top, 10)
            }
        }
        .padding(.bottom, 4)
    }

    private var plannedNotice: some View {
        Text("This story is catalogued but not yet written. It's part of the path ahead. Check back as the library grows.")
            .font(LibraryPalette.Font.interRegular(13.5))
            .lineSpacing(6)
            .foregroundStyle(LibraryPalette.textSecondary)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(LibraryPalette.bgCard)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairline, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func chapterSection(_ story: StoryDetail) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Chapters")
            VStack(spacing: 0) {
                ForEach(Array(story.chapters.enumerated()), id: \.element.id) { index, chapter in
                    ChapterRow(storyId: story.id, chapter: chapter)
                    if index < story.chapters.count - 1 {
                        Divider().overlay(LibraryPalette.hairline)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairline, lineWidth: 1))
        }
    }

    private func characterSection(_ story: StoryDetail) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Characters in this story")
            FlowLayout(spacing: 8) {
                ForEach(story.characters) { character in
                    NavigationLink(value: LibraryRoute.character(id: character.id)) {
                        Text(character.name)
                            .font(LibraryPalette.Font.interMedium(12.5))
                            .foregroundStyle(LibraryPalette.textPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(LibraryPalette.bgCardRaised)
                            .overlay(Capsule().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func concordanceSection(_ threads: [ConcordanceThread], storyId: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionLabel("Scriptural Concordance")
            ForEach(threads) { thread in
                ConcordanceThreadView(thread: thread, currentStoryId: storyId)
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
            Text("Story not found.")
                .font(LibraryPalette.Font.interRegular(14))
                .foregroundStyle(LibraryPalette.textSecondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
    }
}

private struct ChapterRow: View {
    let storyId: String
    let chapter: ChapterListItem

    var body: some View {
        NavigationLink(value: LibraryRoute.chapter(id: chapter.id)) {
            HStack(spacing: 12) {
                Text("\(chapter.sequence)")
                    .font(LibraryPalette.Font.interRegular(12.5))
                    .foregroundStyle(LibraryPalette.textMuted)
                    .frame(width: 20, alignment: .leading)

                Text(chapter.title)
                    .font(LibraryPalette.Font.frauncesMedium(14.5))
                    .foregroundStyle(LibraryPalette.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Spacer(minLength: 0)

                if chapter.completed {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(LibraryPalette.accent)
                } else if chapter.opened {
                    Text("reading")
                        .font(LibraryPalette.Font.interRegular(11.5))
                        .foregroundStyle(LibraryPalette.textMuted)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(chapter.opened && !chapter.completed ? LibraryPalette.bgCardRaised : LibraryPalette.bgCard)
        }
        .buttonStyle(.plain)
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
