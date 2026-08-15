import SwiftUI

// Native counterpart to src/pages/ChapterReader.tsx: same behavior
// (markOpened on load, breadcrumb, "Chapter N · source" kicker, title,
// optional recap, character-highlighted narrative body, significance
// callout, prev/finish/next nav), restyled in LibraryPalette/Fraunces+
// Inter. Character names are highlighted (matching LinkedText.tsx's
// matching logic) but not tappable — there's no native character
// detail screen yet, so this scopes to highlight-only for now.
//
// Prev/next/finish REPLACE (or pop) the top of `navPath` rather than
// pushing, per LibraryRoute's design: back from any chapter always
// lands on that chapter's StoryDetail, no matter how many chapters
// were read in between.
//
// Finishing the last chapter of a story (no `next`) presents
// StoryCompleteView as a full-screen cover rather than popping
// straight back to StoryDetail — a native-only prompt (no web
// equivalent) nudging the reader toward that story's quiz, if one
// exists, before they leave.
struct ChapterReaderView: View {
    let chapterId: String
    @Binding var navPath: [LibraryRoute]

    @EnvironmentObject private var auth: AuthStore
    @State private var chapter: Chapter?
    @State private var loadError = false
    @State private var isFinishing = false
    @State private var showStoryComplete = false
    @State private var completedStoryId = ""
    @State private var completedStoryTitle = ""
    // Local, optimistic copy of the account's textSize — switching size
    // should feel instant mid-chapter, not wait on a round trip. Seeded
    // from the signed-in user on appear and persisted in the background
    // on pick, same pattern as the web reader.
    @State private var textSize: TextSize = .medium
    @Environment(\.dismiss) private var dismiss

    private var textScale: CGFloat {
        switch textSize {
        case .small: 0.88
        case .medium: 1.0
        case .large: 1.22
        }
    }

    private func pickTextSize(_ size: TextSize) {
        guard size != textSize else { return }
        textSize = size
        Task { try? await auth.updateTextSize(size) }
    }

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            if loadError {
                errorState
            } else if let chapter {
                content(chapter)
            } else {
                loadingState
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task(id: chapterId) {
            chapter = nil
            loadError = false
            do {
                let ch = try await APIClient.shared.chapter(id: chapterId)
                chapter = ch
                try? await APIClient.shared.markOpened(chapterId: ch.id)
            } catch {
                loadError = true
            }
        }
        .onAppear {
            if case .signedIn(let user) = auth.status { textSize = user.textSize }
        }
        .fullScreenCover(isPresented: $showStoryComplete) {
            StoryCompleteView(
                storyId: completedStoryId,
                storyTitle: completedStoryTitle,
                onBackToStory: {
                    showStoryComplete = false
                    dismiss()
                },
                onTakeQuiz: {
                    showStoryComplete = false
                    replaceTop(with: .quiz(storyId: completedStoryId))
                }
            )
        }
    }

    private func content(_ chapter: Chapter) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                topRow(chapter)
                header(chapter)

                if let recap = chapter.recap, !recap.isEmpty {
                    recapBlock(recap).padding(.top, 18)
                }

                CharacterLinkedText(
                    text: chapter.body,
                    characters: chapter.characters,
                    font: LibraryPalette.Font.interRegular(15.5 * textScale),
                    textColor: LibraryPalette.textPrimary,
                    highlightColor: LibraryPalette.accent,
                    lineSpacing: 7
                )
                .padding(.top, 22)

                significance(chapter).padding(.top, 26)

                readerNav(chapter).padding(.top, 30)
            }
            .padding(.top, 8)
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    private func topRow(_ chapter: Chapter) -> some View {
        HStack(alignment: .center) {
            breadcrumb(chapter)
            Spacer(minLength: 12)
            textSizePicker
        }
    }

    private func breadcrumb(_ chapter: Chapter) -> some View {
        Button { dismiss() } label: {
            Text("← \(chapter.story.title)")
                .font(LibraryPalette.Font.frauncesRegular(15.5))
                .foregroundStyle(LibraryPalette.textSecondary)
                .lineLimit(1)
        }
        .padding(.vertical, 16)
    }

    // Three progressively larger "A" circles, matching web's picker —
    // deliberately scoped to passage text only (narrative, significance,
    // recap), not this chrome or the chapter title/kicker.
    private var textSizePicker: some View {
        HStack(spacing: 6) {
            ForEach(TextSize.allCases, id: \.self) { size in
                let active = size == textSize
                Button {
                    pickTextSize(size)
                } label: {
                    Text("A")
                        .font(LibraryPalette.Font.frauncesMedium(aSize(for: size)))
                        .foregroundStyle(active ? LibraryPalette.accent : LibraryPalette.textSecondary)
                        .frame(width: 30, height: 30)
                        .background(LibraryPalette.bgCardRaised)
                        .overlay(
                            Circle().stroke(active ? LibraryPalette.accent : LibraryPalette.hairlineStrong, lineWidth: 1)
                        )
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(size.rawValue.capitalized) text")
                .accessibilityAddTraits(active ? [.isSelected] : [])
            }
        }
    }

    private func aSize(for size: TextSize) -> CGFloat {
        switch size {
        case .small: 11
        case .medium: 14
        case .large: 17
        }
    }

    private func header(_ chapter: Chapter) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Chapter \(chapter.sequence) · \(chapter.story.sourceAttribution)")
                .font(LibraryPalette.Font.interSemiBold(11.5))
                .tracking(0.4)
                .foregroundStyle(LibraryPalette.accent)
            Text(chapter.title)
                .font(LibraryPalette.Font.frauncesMedium(28))
                .foregroundStyle(LibraryPalette.textPrimary)
        }
    }

    private func recapBlock(_ recap: String) -> some View {
        (
            Text("Previously  ")
                .font(LibraryPalette.Font.interSemiBold(13))
                .foregroundStyle(LibraryPalette.textPrimary)
            + Text(recap)
                .font(LibraryPalette.Font.frauncesMediumItalic(14.5 * textScale))
                .foregroundStyle(LibraryPalette.textSecondary)
        )
        .lineSpacing(5)
        .padding(14)
        .background(LibraryPalette.bgCardRaised)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairline, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func significance(_ chapter: Chapter) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Significance")
                .font(LibraryPalette.Font.frauncesSemiBold(15))
                .foregroundStyle(LibraryPalette.accent)
            CharacterLinkedText(
                text: chapter.significance,
                characters: chapter.characters,
                font: LibraryPalette.Font.interRegular(13.5 * textScale),
                textColor: LibraryPalette.textSecondary,
                highlightColor: LibraryPalette.accent,
                lineSpacing: 6
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LibraryPalette.bgCard)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func readerNav(_ chapter: Chapter) -> some View {
        HStack(spacing: 10) {
            if let prev = chapter.prev {
                Button {
                    replaceTop(with: .chapter(id: prev.id))
                } label: {
                    Text("← \(prev.title)")
                        .font(LibraryPalette.Font.interSemiBold(13.5))
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 13)
                .foregroundStyle(LibraryPalette.textSecondary)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                Spacer(minLength: 0)
            }

            Button {
                Task { await finishChapter(chapter) }
            } label: {
                Text(chapter.next.map { "Next: \($0.title) →" } ?? "Finish story ✓")
                    .font(LibraryPalette.Font.interSemiBold(13.5))
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 13)
            .background(LibraryPalette.accent)
            .foregroundStyle(LibraryPalette.accentTextOn)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .disabled(isFinishing)
        }
    }

    private func finishChapter(_ chapter: Chapter) async {
        guard !isFinishing else { return }
        isFinishing = true
        defer { isFinishing = false }
        try? await APIClient.shared.markCompleted(chapterId: chapter.id)
        if let next = chapter.next {
            replaceTop(with: .chapter(id: next.id))
        } else {
            completedStoryId = chapter.storyId
            completedStoryTitle = chapter.story.title
            showStoryComplete = true
        }
    }

    private func replaceTop(with route: LibraryRoute) {
        if navPath.isEmpty {
            navPath = [route]
        } else {
            navPath[navPath.count - 1] = route
        }
    }

    private var loadingState: some View {
        VStack {
            ProgressView().tint(LibraryPalette.accent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var errorState: some View {
        Text("Chapter not found.")
            .font(LibraryPalette.Font.interRegular(14))
            .foregroundStyle(LibraryPalette.textSecondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct CharacterLinkedText: View {
    let text: String
    let characters: [CharacterRef]
    let font: Font
    let textColor: Color
    let highlightColor: Color
    let lineSpacing: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: lineSpacing * 2.4) {
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, para in
                paragraphText(para)
                    .font(font)
                    .foregroundStyle(textColor)
                    .lineSpacing(lineSpacing)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var paragraphs: [String] {
        let ns = text as NSString
        guard let regex = try? NSRegularExpression(pattern: "\\n{2,}") else { return [text] }
        var result: [String] = []
        var last = 0
        regex.enumerateMatches(in: text, range: NSRange(location: 0, length: ns.length)) { match, _, _ in
            guard let match else { return }
            result.append(ns.substring(with: NSRange(location: last, length: match.range.location - last)))
            last = match.range.location + match.range.length
        }
        result.append(ns.substring(from: last))
        return result
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    // Longest names/aliases match first, mirroring LinkedText.tsx's
    // sort, so e.g. "Lakshman" wins over a shorter overlapping name.
    private var namePattern: NSRegularExpression? {
        var names: [String] = []
        for c in characters {
            names.append(c.name)
            names.append(contentsOf: c.aliases)
        }
        guard !names.isEmpty else { return nil }
        let sorted = names.sorted { $0.count > $1.count }
        let escaped = sorted.map { NSRegularExpression.escapedPattern(for: $0) }
        let pattern = "\\b(" + escaped.joined(separator: "|") + ")\\b"
        return try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }

    private func paragraphText(_ para: String) -> Text {
        guard let regex = namePattern else { return Text(para) }
        let ns = para as NSString
        let matches = regex.matches(in: para, range: NSRange(location: 0, length: ns.length))
        guard !matches.isEmpty else { return Text(para) }

        var result = Text("")
        var last = 0
        for match in matches {
            let range = match.range
            if range.location > last {
                result = result + Text(ns.substring(with: NSRange(location: last, length: range.location - last)))
            }
            result = result + Text(ns.substring(with: range))
                .foregroundStyle(highlightColor)
                .fontWeight(.semibold)
            last = range.location + range.length
        }
        if last < ns.length {
            result = result + Text(ns.substring(from: last))
        }
        return result
    }
}
