import SwiftUI
import UIKit

public struct ChapterReflectionSheet: View {
    let chapterId: String
    let chapterTitle: String
    let storyTitle: String

    @Environment(\.dismiss) private var dismiss
    @State private var bodyText = ""
    @State private var promptIndex = 0
    @State private var isSaving = false
    @State private var hasSaved = false
    @State private var loadError = false

    private static let prompts = [
        "Where in your life do duty (dharma) and personal attachment pull in opposite directions?",
        "What subtle truth does this threshold ask you to surrender, endure, or accept?",
        "How does the spiritual teaching in this chapter illuminate your present path?",
    ]

    private var activePrompt: String { Self.prompts[promptIndex] }

    public init(chapterId: String, chapterTitle: String, storyTitle: String) {
        self.chapterId = chapterId
        self.chapterTitle = chapterTitle
        self.storyTitle = storyTitle
    }

    public var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // Header
                HStack(alignment: .center) {
                    HStack(spacing: 6) {
                        DiyaFlame()
                            .fill(LibraryPalette.accent)
                            .frame(width: 10, height: 10)
                        Text("DHARMIC REFLECTION")
                            .font(LibraryPalette.Font.interSemiBold(11))
                            .tracking(1.0)
                            .foregroundStyle(LibraryPalette.accent)
                    }

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(LibraryPalette.textMuted)
                            .frame(width: 28, height: 28)
                            .background(LibraryPalette.bgCard)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(LibraryPalette.hairline, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 8)

                Text(chapterTitle)
                    .font(LibraryPalette.Font.frauncesMedium(22))
                    .foregroundStyle(LibraryPalette.textPrimary)
                    .padding(.bottom, 12)

                // Prompt selection
                HStack(spacing: 6) {
                    ForEach(0..<Self.prompts.count, id: \.self) { idx in
                        let isSelected = promptIndex == idx
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            promptIndex = idx
                        } label: {
                            Text("Focus \(idx + 1)")
                                .font(LibraryPalette.Font.interSemiBold(11))
                                .foregroundStyle(isSelected ? LibraryPalette.accent : LibraryPalette.textMuted)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(isSelected ? LibraryPalette.accent.opacity(0.14) : LibraryPalette.bgCard)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(isSelected ? LibraryPalette.accent : LibraryPalette.hairline, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.bottom, 10)

                Text("\"\(activePrompt)\"")
                    .font(LibraryPalette.Font.frauncesMediumItalic(13.5))
                    .lineSpacing(4)
                    .foregroundStyle(LibraryPalette.textSecondary)
                    .padding(12)
                    .background(LibraryPalette.bgCardRaised)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(LibraryPalette.hairline, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.bottom, 12)

                // Text entry
                TextEditor(text: $bodyText)
                    .font(LibraryPalette.Font.interRegular(14))
                    .foregroundStyle(LibraryPalette.textPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(10)
                    .background(LibraryPalette.bgCard)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .frame(minHeight: 120, maxHeight: 180)

                // Footer / Save Button
                HStack {
                    if hasSaved {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(LibraryPalette.accent)
                                .font(.system(size: 13))
                            Text("Saved to journal")
                                .font(LibraryPalette.Font.interRegular(12))
                                .foregroundStyle(LibraryPalette.textMuted)
                        }
                    }

                    Spacer()

                    Button {
                        saveReflection()
                    } label: {
                        Text(isSaving ? "Saving…" : "Save Reflection")
                            .font(LibraryPalette.Font.interSemiBold(13.5))
                            .foregroundStyle(LibraryPalette.accentTextOn)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(LibraryPalette.accent)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    .disabled(isSaving || bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
                }
                .padding(.top, 14)
            }
            .padding(20)
        }
        .task {
            if let r = try? await APIClient.shared.reflection(chapterId: chapterId) {
                bodyText = r.body
                if let idx = Self.prompts.firstIndex(of: r.prompt) {
                    promptIndex = idx
                }
            }
        }
    }

    private func saveReflection() {
        let trimmed = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isSaving = true
        Task {
            do {
                _ = try await APIClient.shared.saveReflection(
                    chapterId: chapterId,
                    prompt: activePrompt,
                    body: trimmed
                )
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                hasSaved = true
            } catch {
                // Ignore
            }
            isSaving = false
        }
    }
}
