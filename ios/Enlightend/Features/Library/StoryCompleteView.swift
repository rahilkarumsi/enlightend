import SwiftUI

// Shown as a full-screen cover when the last chapter of a story is
// finished (ChapterReaderView's "Finish story ✓"). Checks whether a
// quiz exists for the story — quizzes are keyed one-per-story, and
// only exist for stories that have been written in full — and, if
// so, offers it as a natural next step; otherwise just a way back to
// the story. This prompt is a native-only addition with no web
// equivalent.
struct StoryCompleteView: View {
    let storyId: String
    let storyTitle: String
    let onBackToStory: () -> Void
    let onTakeQuiz: () -> Void

    @State private var quiz: QuizDetail?

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x4A3323), Color(hex: 0x2E2013)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                    .frame(width: 72, height: 72)
                    .overlay(DiyaIcon().frame(width: 30, height: 30))
                    .padding(.bottom, 24)

                Text("Story complete")
                    .font(LibraryPalette.Font.frauncesMedium(26))
                    .foregroundStyle(LibraryPalette.textPrimary)
                    .padding(.bottom, 8)

                Text("You've finished every chapter of \(storyTitle).")
                    .font(LibraryPalette.Font.interRegular(14))
                    .foregroundStyle(LibraryPalette.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)

                Spacer()

                VStack(spacing: 12) {
                    if let quiz {
                        VStack(spacing: 4) {
                            Text("Test what stayed with you")
                                .font(LibraryPalette.Font.frauncesMedium(15.5))
                                .foregroundStyle(LibraryPalette.textPrimary)
                            Text("\(quiz.questions.count) question\(quiz.questions.count == 1 ? "" : "s")")
                                .font(LibraryPalette.Font.interRegular(12.5))
                                .foregroundStyle(LibraryPalette.textMuted)
                        }
                        .padding(.bottom, 4)

                        Button(action: onTakeQuiz) {
                            Text("Take the quiz")
                                .font(LibraryPalette.Font.interSemiBold(14.5))
                                .frame(maxWidth: .infinity)
                        }
                        .padding(.vertical, 13)
                        .background(LibraryPalette.accent)
                        .foregroundStyle(LibraryPalette.accentTextOn)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button(action: onBackToStory) {
                        Text("Back to story")
                            .font(LibraryPalette.Font.interSemiBold(14.5))
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 13)
                    .foregroundStyle(quiz == nil ? LibraryPalette.accentTextOn : LibraryPalette.textSecondary)
                    .background(quiz == nil ? LibraryPalette.accent : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(quiz == nil ? Color.clear : LibraryPalette.hairlineStrong, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 40)
            }
        }
        .task(id: storyId) {
            quiz = try? await APIClient.shared.quiz(storyId: storyId)
        }
    }
}
