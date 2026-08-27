import SwiftUI
import UIKit

// Native counterpart to src/pages/ChapterReader.tsx: same behavior
// (markOpened on load, breadcrumb, "Chapter N · source" kicker, title,
// optional recap, character-highlighted narrative body, significance
// callout, prev/finish/next nav), restyled in LibraryPalette/Fraunces+
// Inter.
//
// Character names and aliases are interactive: tapping any character
// presents an illuminated genealogy sheet (CharacterDetailView) with
// their family, divine bonds, and appearances across the epics,
// letting readers explore sacred lore without losing their place.
//
// Prev/next/finish REPLACE (or pop) the top of `navPath` rather than
// pushing, per LibraryRoute's design: back from any chapter always
// lands on that chapter's StoryDetail, no matter how many chapters
// were read in between.
//
// Finishing the last chapter of a story (no `next`) presents
// StoryCompleteView as a full-screen cover rather than popping
// straight back to StoryDetail: a native-only prompt (no web
// equivalent) nudging the reader toward that story's quiz, if one
// exists, before they leave.
//
// Integrated with AudioReaderStore and TanpuraSynthesizer: readers can
// listen to an unhurried, natural speech recitation paired with an
// acoustic tanpura drone, complete with lock-screen Now Playing controls,
// synchronized paragraph tracking, and background playback.
struct ChapterReaderView: View {
    let chapterId: String
    @Binding var navPath: [LibraryRoute]

    private struct CharacterSheetItem: Identifiable {
        let id: String
    }

    @EnvironmentObject private var auth: AuthStore
    @ObservedObject private var audioStore = AudioReaderStore.shared
    @State private var chapter: Chapter?
    @State private var loadError = false
    @State private var isFinishing = false
    @State private var showStoryComplete = false
    @State private var showAudioSheet = false
    @State private var showReflectionSheet = false
    @State private var completedStoryId = ""
    @State private var completedStoryTitle = ""
    @State private var activeCharacter: CharacterSheetItem?
    @State private var activeGlossaryEntry: GlossaryEntry?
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
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        textSize = size
        Task { try? await auth.updateTextSize(size) }
    }

    private func showCharacterSheet(for characterId: String) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        activeCharacter = CharacterSheetItem(id: characterId)
    }

    private func showGlossarySheet(for entry: GlossaryEntry) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        activeGlossaryEntry = entry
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
                audioStore.loadChapter(ch)
            } catch {
                loadError = true
            }
        }
        .onAppear {
            if case .signedIn(let user) = auth.status { textSize = user.textSize }
        }
        .sheet(isPresented: $showAudioSheet) {
            AudioCompanionSheet()
                .presentationDetents([.fraction(0.72), .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $activeCharacter) { item in
            NavigationStack {
                CharacterDetailView(characterId: item.id)
                    .navigationDestination(for: LibraryRoute.self) { route in
                        switch route {
                        case .character(let nextId):
                            CharacterDetailView(characterId: nextId)
                        case .story(let storyId):
                            StoryDetailView(storyId: storyId)
                        default:
                            EmptyView()
                        }
                    }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $activeGlossaryEntry) { entry in
            DharmicGlossSheet(entry: entry)
                .presentationDetents([.fraction(0.55), .medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showReflectionSheet) {
            if let chapter {
                ChapterReflectionSheet(
                    chapterId: chapter.id,
                    chapterTitle: chapter.title,
                    storyTitle: chapter.storyTitle
                )
                .presentationDetents([.fraction(0.65), .large])
                .presentationDragIndicator(.visible)
            }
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
        ZStack(alignment: .bottom) {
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
                        lineSpacing: 7,
                        onSelectCharacter: showCharacterSheet,
                        onSelectGlossary: showGlossarySheet
                    )
                    .padding(.top, 22)

                    if let shloka = SacredShloka.forChapter(id: chapter.id) {
                        SacredShlokaCardView(shloka: shloka)
                            .padding(.top, 24)
                    }

                    significance(chapter).padding(.top, 26)

                    reflectionCallout(chapter).padding(.top, 20)

                    readerNav(chapter).padding(.top, 30)
                }
                .padding(.top, 8)
                .padding(.horizontal, 20)
                .padding(.bottom, audioStore.state != .idle ? 84 : 40)
            }

            if audioStore.state != .idle {
                miniAudioBar(chapter)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private func miniAudioBar(_ chapter: Chapter) -> some View {
        Button {
            showAudioSheet = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: audioStore.state == .playing ? "waveform" : "headphones")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(LibraryPalette.accent)

                VStack(alignment: .leading, spacing: 1) {
                    Text(chapter.title)
                        .font(LibraryPalette.Font.frauncesMedium(13.5))
                        .foregroundStyle(LibraryPalette.textPrimary)
                        .lineLimit(1)
                    Text("Paragraph \(audioStore.currentParagraphIndex + 1) of \(max(1, audioStore.paragraphs.count))")
                        .font(LibraryPalette.Font.interRegular(11))
                        .foregroundStyle(LibraryPalette.textSecondary)
                }

                Spacer()

                Button {
                    audioStore.togglePlayPause()
                } label: {
                    Image(systemName: audioStore.state == .playing ? "pause.fill" : "play.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(LibraryPalette.accent)
                        .frame(width: 32, height: 32)
                        .background(LibraryPalette.bgCard)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(LibraryPalette.bgCardRaised)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .buttonStyle(.plain)
    }

    private func topRow(_ chapter: Chapter) -> some View {
        HStack(alignment: .center, spacing: 10) {
            breadcrumb(chapter)
            Spacer(minLength: 8)
            audioButton(chapter)
            reflectionButton(chapter)
            textSizePicker
        }
    }

    private func reflectionButton(_ chapter: Chapter) -> some View {
        Button {
            showReflectionSheet = true
        } label: {
            ZStack {
                Circle()
                    .fill(LibraryPalette.bgCardRaised)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
                    )

                Image(systemName: "square.and.pencil")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(LibraryPalette.textSecondary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Dharmic reflection")
    }

    private func audioButton(_ chapter: Chapter) -> some View {
        Button {
            audioStore.loadChapter(chapter)
            showAudioSheet = true
        } label: {
            ZStack {
                Circle()
                    .fill(LibraryPalette.bgCardRaised)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Circle().stroke(
                            audioStore.state == .playing ? LibraryPalette.accent : LibraryPalette.hairlineStrong,
                            lineWidth: 1
                        )
                    )

                Image(systemName: audioStore.state == .playing ? "waveform" : "headphones")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(audioStore.state == .playing ? LibraryPalette.accent : LibraryPalette.textSecondary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Sacred audio companion")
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
                lineSpacing: 6,
                onSelectCharacter: showCharacterSheet,
                onSelectGlossary: showGlossarySheet
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LibraryPalette.bgCard)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func reflectionCallout(_ chapter: Chapter) -> some View {
        Button {
            showReflectionSheet = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(LibraryPalette.accent.opacity(0.12))
                        .frame(width: 36, height: 36)
                    DiyaFlame()
                        .fill(LibraryPalette.accent)
                        .frame(width: 14, height: 14)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Reflect on this Teaching")
                        .font(LibraryPalette.Font.frauncesSemiBold(14))
                        .foregroundStyle(LibraryPalette.textPrimary)
                    Text("Capture your personal contemplation and spiritual takeaways.")
                        .font(LibraryPalette.Font.interRegular(12))
                        .foregroundStyle(LibraryPalette.textMuted)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
            .padding(14)
            .background(LibraryPalette.bgCard)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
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
        UINotificationFeedbackGenerator().notificationOccurred(.success)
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
    let onSelectCharacter: (String) -> Void
    var onSelectGlossary: ((GlossaryEntry) -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: lineSpacing * 2.4) {
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, para in
                Text(paragraphAttributedString(para))
                    .lineSpacing(lineSpacing)
                    .tint(highlightColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .environment(\.openURL, OpenURLAction { url in
            if url.scheme == "character" {
                let host = url.host ?? ""
                let path = url.lastPathComponent
                let raw = host.isEmpty ? path : host
                let clean = raw.trimmingCharacters(in: CharacterSet(charactersIn: "/:"))
                if !clean.isEmpty {
                    onSelectCharacter(clean)
                    return .handled
                }
            } else if url.scheme == "glossary" {
                let host = url.host ?? ""
                let path = url.lastPathComponent
                let raw = host.isEmpty ? path : host
                let clean = raw.trimmingCharacters(in: CharacterSet(charactersIn: "/:"))
                if let entry = DharmicGlossary.entry(for: clean) {
                    onSelectGlossary?(entry)
                    return .handled
                }
            }
            return .systemAction
        })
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

    private var nameToIdMap: [String: String] {
        var map: [String: String] = [:]
        for c in characters {
            map[c.name.lowercased()] = c.id
            for alias in c.aliases {
                map[alias.lowercased()] = c.id
            }
        }
        return map
    }

    // Longest names/aliases and glossary terms match first, mirroring LinkedText.tsx's
    // sort, so e.g. "Lakshman" wins over a shorter overlapping name.
    private var tokenPattern: NSRegularExpression? {
        var tokens: [String] = []
        for c in characters {
            tokens.append(c.name)
            tokens.append(contentsOf: c.aliases)
        }
        if onSelectGlossary != nil {
            for g in DharmicGlossary.allTerms {
                tokens.append(g.term)
                tokens.append(contentsOf: g.aliases)
            }
        }
        guard !tokens.isEmpty else { return nil }
        let sorted = tokens.sorted { $0.count > $1.count }
        let escaped = sorted.map { NSRegularExpression.escapedPattern(for: $0) }
        let pattern = "\\b(" + escaped.joined(separator: "|") + ")\\b"
        return try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }

    private func paragraphAttributedString(_ para: String) -> AttributedString {
        guard let regex = tokenPattern else {
            var plain = AttributedString(para)
            plain.font = font
            plain.foregroundColor = textColor
            return plain
        }
        let ns = para as NSString
        let matches = regex.matches(in: para, range: NSRange(location: 0, length: ns.length))
        guard !matches.isEmpty else {
            var plain = AttributedString(para)
            plain.font = font
            plain.foregroundColor = textColor
            return plain
        }

        var result = AttributedString()
        var last = 0
        for match in matches {
            let range = match.range
            if range.location > last {
                let chunk = ns.substring(with: NSRange(location: last, length: range.location - last))
                var plain = AttributedString(chunk)
                plain.font = font
                plain.foregroundColor = textColor
                result.append(plain)
            }

            let matchedToken = ns.substring(with: range)
            let lower = matchedToken.lowercased()
            if let charId = nameToIdMap[lower], let url = URL(string: "character://\(charId)") {
                var run = AttributedString(matchedToken)
                run.font = font.bold()
                run.foregroundColor = highlightColor
                run.underlineStyle = .single
                run.link = url
                result.append(run)
            } else if let glossEntry = DharmicGlossary.entry(for: lower),
                      let url = URL(string: "glossary://\(glossEntry.id)") {
                var run = AttributedString(matchedToken)
                run.font = font
                run.foregroundColor = LibraryPalette.accent
                run.underlineStyle = .single
                run.link = url
                result.append(run)
            } else {
                var plain = AttributedString(matchedToken)
                plain.font = font
                plain.foregroundColor = textColor
                result.append(plain)
            }
            last = range.location + range.length
        }
        if last < ns.length {
            let chunk = ns.substring(from: last)
            var plain = AttributedString(chunk)
            plain.font = font
            plain.foregroundColor = textColor
            result.append(plain)
        }
        return result
    }
    }
}
