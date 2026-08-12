import SwiftUI

// Native counterpart to src/pages/Quizzes.tsx: same behavior (fetch the
// flat, already-ordered quiz list, group consecutive entries by epic
// without re-sorting, show question count + best score per card),
// styled in LibraryPalette/Fraunces+Inter to match the rest of the
// Library feature.
struct QuizzesListView: View {
    @State private var quizzes: [QuizSummary]?
    @State private var loadError = false

    private struct EpicGroup: Identifiable {
        var id: String { epic }
        let epic: String
        let quizzes: [QuizSummary]
    }

    private var groups: [EpicGroup] {
        guard let quizzes else { return [] }
        var groups: [EpicGroup] = []
        for quiz in quizzes {
            if let last = groups.last, last.epic == quiz.epic {
                groups[groups.count - 1] = EpicGroup(epic: last.epic, quizzes: last.quizzes + [quiz])
            } else {
                groups.append(EpicGroup(epic: quiz.epic, quizzes: [quiz]))
            }
        }
        return groups
    }

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            if loadError {
                errorState
            } else if quizzes == nil {
                loadingState
            } else {
                content
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            do {
                quizzes = try await APIClient.shared.quizzes()
            } catch {
                loadError = true
            }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                topBar
                header

                if let quizzes, quizzes.isEmpty {
                    emptyState.padding(.top, 22)
                } else {
                    ForEach(groups) { group in
                        epicGroup(group).padding(.bottom, 26)
                    }
                }

                footer.padding(.top, 6)
            }
            .padding(.top, 8)
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            BackButton()
            Spacer()
        }
        .padding(.vertical, 16)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Quizzes")
                .font(LibraryPalette.Font.frauncesMedium(30))
                .foregroundStyle(LibraryPalette.textPrimary)
            Text("A quiet way to check what stayed with you. One quiz for every story that's been written in full.")
                .font(LibraryPalette.Font.interRegular(14))
                .lineSpacing(6)
                .foregroundStyle(LibraryPalette.textSecondary)
        }
        .padding(.bottom, 22)
    }

    private var emptyState: some View {
        Text("No quizzes yet — they'll appear here as stories are written.")
            .font(LibraryPalette.Font.interRegular(13.5))
            .lineSpacing(6)
            .foregroundStyle(LibraryPalette.textSecondary)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(LibraryPalette.bgCard)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairline, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func epicGroup(_ group: EpicGroup) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(group.epic)
                .font(LibraryPalette.Font.frauncesMedium(17))
                .foregroundStyle(LibraryPalette.textPrimary)
                .padding(.horizontal, 2)

            VStack(spacing: 0) {
                ForEach(Array(group.quizzes.enumerated()), id: \.element.id) { index, quiz in
                    NavigationLink(value: LibraryRoute.quiz(storyId: quiz.storyId)) {
                        quizRow(quiz)
                    }
                    .buttonStyle(.plain)
                    if index < group.quizzes.count - 1 {
                        Divider().overlay(LibraryPalette.hairline)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairline, lineWidth: 1))
        }
    }

    private func quizRow(_ quiz: QuizSummary) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(quiz.section)
                    .font(LibraryPalette.Font.interSemiBold(10.5))
                    .tracking(0.4)
                    .foregroundStyle(LibraryPalette.accent)
                Text(quiz.title)
                    .font(LibraryPalette.Font.frauncesMedium(15.5))
                    .foregroundStyle(LibraryPalette.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text(metaText(quiz))
                    .font(LibraryPalette.Font.interRegular(12))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(LibraryPalette.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(LibraryPalette.bgCard)
    }

    private func metaText(_ quiz: QuizSummary) -> String {
        let questionWord = quiz.questionCount == 1 ? "question" : "questions"
        var text = "\(quiz.questionCount) \(questionWord)"
        if let bestScore = quiz.bestScore, let bestTotal = quiz.bestTotal {
            text += " · Best: \(bestScore) of \(bestTotal)"
        }
        return text
    }

    private var footer: some View {
        Text("These questions are a first draft awaiting review alongside their stories. They check comprehension, not memorization — retake any quiz as often as you like.")
            .font(LibraryPalette.Font.frauncesMediumItalic(12.5))
            .lineSpacing(5)
            .foregroundStyle(LibraryPalette.textMuted)
            .padding(.top, 10)
    }

    private var loadingState: some View {
        ProgressView().tint(LibraryPalette.accent)
    }

    private var errorState: some View {
        VStack(alignment: .leading, spacing: 10) {
            BackButton()
            Text("Could not reach the quizzes.")
                .font(LibraryPalette.Font.interRegular(14))
                .foregroundStyle(LibraryPalette.textSecondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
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
