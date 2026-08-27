import SwiftUI
import UIKit

struct JournalView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var reflections: [DharmicReflection] = []
    @State private var selectedEpic: String = "All"
    @State private var isLoading = true
    @State private var loadError = false
    @State private var editingReflection: DharmicReflection?

    private var availableEpics: [String] {
        let epics = Set(reflections.compactMap { $0.epic }).sorted()
        return ["All"] + epics
    }

    private var filteredReflections: [DharmicReflection] {
        if selectedEpic == "All" {
            return reflections
        }
        return reflections.filter { $0.epic == selectedEpic }
    }

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                topBar

                if isLoading {
                    loadingView
                } else if reflections.isEmpty {
                    emptyView
                } else {
                    filterBar
                    reflectionsList
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await fetchReflections()
        }
        .sheet(item: $editingReflection) { ref in
            ChapterReflectionSheet(
                chapterId: ref.chapterId,
                chapterTitle: ref.chapterTitle ?? "Chapter Reflection",
                storyTitle: ref.storyTitle ?? ""
            )
            .presentationDetents([.fraction(0.65), .large])
            .presentationDragIndicator(.visible)
            .onDisappear {
                Task { await fetchReflections() }
            }
        }
    }

    private var topBar: some View {
        HStack(alignment: .center, spacing: 14) {
            Button {
                dismiss()
            } label: {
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
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 1) {
                Text("Spiritual Journal")
                    .font(LibraryPalette.Font.frauncesMedium(18))
                    .foregroundStyle(LibraryPalette.textPrimary)
                Text("\(reflections.count) \(reflections.count == 1 ? "reflection" : "reflections") recorded")
                    .font(LibraryPalette.Font.interRegular(11))
                    .foregroundStyle(LibraryPalette.textMuted)
            }

            Spacer()

            if !reflections.isEmpty {
                Button {
                    shareJournalDigest()
                } label: {
                    Circle()
                        .fill(LibraryPalette.bgCardRaised)
                        .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                        .frame(width: 32, height: 32)
                        .overlay(
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(LibraryPalette.textPrimary)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Export journal digest")
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(availableEpics, id: \.self) { epic in
                    let isSelected = selectedEpic == epic
                    Button {
                        selectedEpic = epic
                    } label: {
                        Text(epic)
                            .font(LibraryPalette.Font.interSemiBold(11.5))
                            .foregroundStyle(isSelected ? LibraryPalette.accentTextOn : LibraryPalette.textSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(isSelected ? LibraryPalette.accent : LibraryPalette.bgCardRaised)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(isSelected ? LibraryPalette.accent : LibraryPalette.hairlineStrong, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
    }

    private var reflectionsList: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                ForEach(filteredReflections) { ref in
                    reflectionCard(ref)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .padding(.bottom, 40)
        }
    }

    private func reflectionCard(_ ref: DharmicReflection) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                if let epic = ref.epic {
                    Text(epic.uppercased())
                        .font(LibraryPalette.Font.interSemiBold(10))
                        .tracking(0.8)
                        .foregroundStyle(LibraryPalette.accent)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(LibraryPalette.accent.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }

                Spacer()

                Text(formattedDate(ref.updatedAt))
                    .font(LibraryPalette.Font.interRegular(11))
                    .foregroundStyle(LibraryPalette.textMuted)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(ref.chapterTitle ?? "Chapter")
                    .font(LibraryPalette.Font.frauncesSemiBold(16))
                    .foregroundStyle(LibraryPalette.textPrimary)

                if let story = ref.storyTitle {
                    Text(story)
                        .font(LibraryPalette.Font.interRegular(12))
                        .foregroundStyle(LibraryPalette.textMuted)
                }
            }

            if !ref.prompt.isEmpty {
                Text("\"\(ref.prompt)\"")
                    .font(LibraryPalette.Font.frauncesMediumItalic(12.5))
                    .foregroundStyle(LibraryPalette.textSecondary)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(LibraryPalette.bgCardRaised)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }

            Text(ref.body)
                .font(LibraryPalette.Font.interRegular(13.5))
                .lineSpacing(4)
                .foregroundStyle(LibraryPalette.textPrimary)

            HStack {
                Button {
                    editingReflection = ref
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "pencil")
                            .font(.system(size: 11))
                        Text("Edit")
                            .font(LibraryPalette.Font.interSemiBold(11.5))
                    }
                    .foregroundStyle(LibraryPalette.accent)
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    Task {
                        try? await APIClient.shared.deleteReflection(chapterId: ref.chapterId)
                        await fetchReflections()
                    }
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 12))
                        .foregroundStyle(LibraryPalette.textMuted)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 4)
        }
        .padding(16)
        .background(LibraryPalette.bgCard)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView()
                .tint(LibraryPalette.accent)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var emptyView: some View {
        VStack(spacing: 12) {
            Spacer()
            DiyaFlame()
                .fill(LibraryPalette.accent.opacity(0.4))
                .frame(width: 32, height: 32)
            Text("No Reflections Yet")
                .font(LibraryPalette.Font.frauncesSemiBold(18))
                .foregroundStyle(LibraryPalette.textPrimary)
            Text("Pause after reading any chapter to record your contemplative insights and dharmic questions.")
                .font(LibraryPalette.Font.interRegular(13))
                .foregroundStyle(LibraryPalette.textMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private func fetchReflections() async {
        do {
            reflections = try await APIClient.shared.reflections()
        } catch {
            loadError = true
        }
        isLoading = false
    }

    private func formattedDate(_ iso: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: iso) ?? ISO8601DateFormatter().date(from: iso) else {
            return iso
        }
        let display = DateFormatter()
        display.dateStyle = .medium
        return display.string(from: date)
    }

    private func shareJournalDigest() {
        var text = "# Spiritual Reflections & Dharmic Journal\n\n"
        for r in reflections {
            text += "## \(r.chapterTitle ?? "Chapter") (\(r.epic ?? "Epic"))\n"
            text += "*Prompt: \(r.prompt)*\n\n"
            text += "\(r.body)\n\n"
            text += "---\n\n"
        }
        let av = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first?.rootViewController {
            root.present(av, animated: true)
        }
    }
}
