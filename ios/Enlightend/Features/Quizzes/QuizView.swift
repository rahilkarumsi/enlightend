import SwiftUI
import UIKit

// Native counterpart to src/pages/Quiz.tsx: same three-phase flow
// (intro → one question at a time with instant "check answer" reveal
// → results with a full review list), same scoring logic (recomputed
// server-side via submitQuiz, never trusted client-side), styled in
// LibraryPalette/Fraunces+Inter. Matches the web app's restrained
// correct/incorrect treatment — an accent wash + "Correct" tag, no red
// for a wrong pick, just a muted "Your answer" tag — this is a
// comprehension check, not a proctored exam.
//
// Choices are shuffled dynamically per attempt while mapping back
// to canonical question indices, eliminating position bias and
// paired with tactile haptics on selection, verification, and completion.
struct QuizView: View {
    let storyId: String

    private enum Phase { case intro, question, results }

    @State private var quiz: QuizDetail?
    @State private var loadError = false

    @State private var phase: Phase = .intro
    @State private var index = 0
    @State private var answers: [String: Int] = [:]
    @State private var shuffleMap: [String: [Int]] = [:]
    @State private var checked = false
    @State private var submitting = false
    @State private var finalScore: Int?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            if loadError {
                errorState
            } else if let quiz {
                switch phase {
                case .intro: introView(quiz)
                case .question: questionView(quiz)
                case .results: resultsView(quiz)
                }
            } else {
                loadingState
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task(id: storyId) {
            quiz = nil
            loadError = false
            phase = .intro
            finalScore = nil
            do {
                quiz = try await APIClient.shared.quiz(storyId: storyId)
            } catch {
                loadError = true
            }
        }
    }

    private func begin() {
        answers = [:]
        index = 0
        checked = false
        finalScore = nil
        var newMap: [String: [Int]] = [:]
        if let questions = quiz?.questions {
            for q in questions {
                newMap[q.id] = Array(0..<q.choices.count).shuffled()
            }
        }
        shuffleMap = newMap
        phase = .question
    }

    private func advance(_ quiz: QuizDetail) {
        guard checked else {
            checked = true
            let question = quiz.questions[index]
            let isCorrect = answers[question.id] == question.correctIndex
            if isCorrect {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } else {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
            return
        }
        let isLast = index == quiz.questions.count - 1
        guard isLast else {
            index += 1
            checked = false
            return
        }
        guard !submitting else { return }
        submitting = true
        Task {
            let payload = quiz.questions.map {
                QuizAnswer(questionId: $0.id, choiceIndex: answers[$0.id] ?? -1)
            }
            do {
                let result = try await APIClient.shared.submitQuiz(storyId: quiz.storyId, answers: payload)
                finalScore = result.score
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                phase = .results
            } catch {
                loadError = true
            }
            submitting = false
        }
    }

    // MARK: - Intro

    private func introView(_ quiz: QuizDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                breadcrumb
                VStack(alignment: .leading, spacing: 10) {
                    Text("\(quiz.epic) · \(quiz.section)")
                        .font(LibraryPalette.Font.interSemiBold(11.5))
                        .tracking(0.4)
                        .foregroundStyle(LibraryPalette.accent)
                    Text(quiz.title)
                        .font(LibraryPalette.Font.frauncesMedium(30))
                        .foregroundStyle(LibraryPalette.textPrimary)
                    Text(introSubtitle(quiz))
                        .font(LibraryPalette.Font.interRegular(14))
                        .lineSpacing(6)
                        .foregroundStyle(LibraryPalette.textSecondary)

                    if let reviewFlag = quiz.reviewFlag, !reviewFlag.isEmpty {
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
                        .padding(.top, 4)
                    }

                    Button { begin() } label: {
                        Text(quiz.attemptsCount > 0 ? "Retake quiz" : "Begin quiz")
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
            .padding(.top, 8)
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    private func introSubtitle(_ quiz: QuizDetail) -> String {
        let questionWord = quiz.questions.count == 1 ? "question" : "questions"
        var text = "\(quiz.questions.count) \(questionWord)."
        if quiz.attemptsCount > 0, let bestScore = quiz.bestScore, let bestTotal = quiz.bestTotal {
            text += " Best so far: \(bestScore) of \(bestTotal)."
        } else {
            text += " You haven't taken this one yet."
        }
        return text
    }

    // MARK: - Question

    private func questionView(_ quiz: QuizDetail) -> some View {
        let question = quiz.questions[index]
        let selected = answers[question.id]
        let isLast = index == quiz.questions.count - 1
        let order = shuffleMap[question.id] ?? Array(0..<question.choices.count)

        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                breadcrumb

                VStack(alignment: .leading, spacing: 8) {
                    Text("Question \(index + 1) of \(quiz.questions.count)")
                        .font(LibraryPalette.Font.interSemiBold(11.5))
                        .tracking(0.4)
                        .foregroundStyle(LibraryPalette.accent)
                    Text(question.prompt)
                        .font(LibraryPalette.Font.frauncesMedium(24))
                        .foregroundStyle(LibraryPalette.textPrimary)
                }
                .padding(.bottom, 20)

                VStack(spacing: 10) {
                    ForEach(order, id: \.self) { origIdx in
                        let choice = question.choices[origIdx]
                        let isSelected = selected == origIdx
                        let isCorrectChoice = origIdx == question.correctIndex
                        choiceRow(
                            choice: choice,
                            isSelected: isSelected,
                            isCorrectChoice: isCorrectChoice,
                            checked: checked
                        ) {
                            guard !checked else { return }
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            answers[question.id] = origIdx
                        }
                    }
                }

                if checked {
                    dharmicInsightCard(explanation: question.explanation, quiz: quiz)
                }

                Button { advance(quiz) } label: {
                    Text(questionButtonLabel(isLast: isLast))
                        .font(LibraryPalette.Font.interSemiBold(14.5))
                        .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 13)
                .background(LibraryPalette.accent)
                .foregroundStyle(LibraryPalette.accentTextOn)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .opacity(selected == nil || submitting ? 0.5 : 1)
                .disabled(selected == nil || submitting)
                .padding(.top, 26)
            }
            .padding(.top, 8)
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    private func questionButtonLabel(isLast: Bool) -> String {
        if !checked { return "Check answer" }
        if !isLast { return "Next question →" }
        return submitting ? "Scoring…" : "See results"
    }

    private func choiceRow(
        choice: String, isSelected: Bool, isCorrectChoice: Bool, checked: Bool, action: @escaping () -> Void
    ) -> some View {
        let revealCorrect = checked && isCorrectChoice
        let revealWrongPick = checked && isSelected && !isCorrectChoice

        return Button(action: action) {
            HStack(spacing: 10) {
                Text(choice)
                    .font(LibraryPalette.Font.interRegular(14.5))
                    .foregroundStyle(revealWrongPick ? LibraryPalette.textMuted : LibraryPalette.textPrimary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                if revealCorrect {
                    Text("CORRECT")
                        .font(LibraryPalette.Font.interSemiBold(10))
                        .tracking(0.6)
                        .foregroundStyle(LibraryPalette.accent)
                } else if revealWrongPick {
                    Text("YOUR ANSWER")
                        .font(LibraryPalette.Font.interSemiBold(10))
                        .tracking(0.6)
                        .foregroundStyle(LibraryPalette.textMuted)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(revealCorrect ? LibraryPalette.accent.opacity(0.14) : LibraryPalette.bgCard)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected && !checked ? LibraryPalette.accent : LibraryPalette.hairlineStrong,
                        lineWidth: isSelected && !checked ? 1.5 : 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .disabled(checked)
    }

    // MARK: - Results

    private func resultsView(_ quiz: QuizDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Quiz complete")
                    .font(LibraryPalette.Font.frauncesMedium(26))
                    .foregroundStyle(LibraryPalette.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 8)
                    .padding(.bottom, 22)

                VStack(spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(finalScore ?? 0)")
                            .font(LibraryPalette.Font.frauncesMedium(44))
                            .foregroundStyle(LibraryPalette.accent)
                        Text("of \(quiz.questions.count)")
                            .font(LibraryPalette.Font.frauncesRegular(20))
                            .foregroundStyle(LibraryPalette.textMuted)
                    }
                    Text(reflection(score: finalScore ?? 0, total: quiz.questions.count))
                        .font(LibraryPalette.Font.frauncesMediumItalic(13.5))
                        .foregroundStyle(LibraryPalette.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 30)

                Text("REVIEW")
                    .font(LibraryPalette.Font.interSemiBold(11))
                    .tracking(1.2)
                    .foregroundStyle(LibraryPalette.textMuted)
                    .padding(.bottom, 14)

                VStack(alignment: .leading, spacing: 24) {
                    ForEach(Array(quiz.questions.enumerated()), id: \.element.id) { qi, q in
                        reviewItem(q, index: qi)
                    }
                }

                HStack(spacing: 10) {
                    Button { dismiss() } label: {
                        Text("← Quizzes")
                            .font(LibraryPalette.Font.interSemiBold(13.5))
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 13)
                    .foregroundStyle(LibraryPalette.textSecondary)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    Button { begin() } label: {
                        Text("Retake quiz")
                            .font(LibraryPalette.Font.interSemiBold(13.5))
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 13)
                    .background(LibraryPalette.accent)
                    .foregroundStyle(LibraryPalette.accentTextOn)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.top, 30)
            }
            .padding(.top, 8)
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    private func reviewItem(_ q: QuizQuestion, index: Int) -> some View {
        let yourIndex = answers[q.id]
        let order = shuffleMap[q.id] ?? Array(0..<q.choices.count)
        return VStack(alignment: .leading, spacing: 10) {
            Text("\(index + 1). \(q.prompt)")
                .font(LibraryPalette.Font.frauncesMedium(15))
                .foregroundStyle(LibraryPalette.textPrimary)

            VStack(spacing: 8) {
                ForEach(order, id: \.self) { origIdx in
                    let choice = q.choices[origIdx]
                    let isCorrect = origIdx == q.correctIndex
                    let isYours = origIdx == yourIndex
                    HStack(spacing: 10) {
                        Text(choice)
                            .font(LibraryPalette.Font.interRegular(13.5))
                            .foregroundStyle(isYours && !isCorrect ? LibraryPalette.textMuted : LibraryPalette.textPrimary)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 8)
                        if isCorrect {
                            Text("CORRECT")
                                .font(LibraryPalette.Font.interSemiBold(9.5))
                                .tracking(0.5)
                                .foregroundStyle(LibraryPalette.accent)
                        } else if isYours {
                            Text("YOUR ANSWER")
                                .font(LibraryPalette.Font.interSemiBold(9.5))
                                .tracking(0.5)
                                .foregroundStyle(LibraryPalette.textMuted)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(isCorrect ? LibraryPalette.accent.opacity(0.14) : LibraryPalette.bgCard)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(LibraryPalette.hairline, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }

            dharmicInsightCard(explanation: q.explanation, quiz: quiz)
        }
    }

    private func dharmicInsightCard(explanation: String, quiz: QuizDetail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Circle()
                    .fill(LibraryPalette.accent)
                    .frame(width: 6, height: 6)
                Text("DHARMIC INSIGHT")
                    .font(LibraryPalette.Font.interSemiBold(10))
                    .tracking(1.0)
                    .foregroundStyle(LibraryPalette.accent)
                Spacer()
                Text(quiz.sourceAttribution)
                    .font(LibraryPalette.Font.interRegular(10.5))
                    .foregroundStyle(LibraryPalette.textMuted)
                    .lineLimit(1)
            }

            Text(explanation)
                .font(LibraryPalette.Font.frauncesMediumItalic(13.5))
                .lineSpacing(5)
                .foregroundStyle(LibraryPalette.textPrimary)
        }
        .padding(14)
        .background(LibraryPalette.bgCardRaised)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairline, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.top, 4)
    }

    private func reflection(score: Int, total: Int) -> String {
        let ratio = total > 0 ? Double(score) / Double(total) : 0
        if ratio == 1 { return "You have carried every part of this story with you." }
        if ratio >= 0.6 { return "You know this story well, though a detail or two is worth another look." }
        return "Worth reading again. The story has more to give."
    }

    // MARK: - Shared

    private var breadcrumb: some View {
        Button { dismiss() } label: {
            Text("← Quizzes")
                .font(LibraryPalette.Font.frauncesRegular(15.5))
                .foregroundStyle(LibraryPalette.textSecondary)
        }
        .padding(.vertical, 16)
    }

    private var loadingState: some View {
        ProgressView().tint(LibraryPalette.accent)
    }

    private var errorState: some View {
        VStack(alignment: .leading, spacing: 10) {
            breadcrumb
            Text("Quiz not found.")
                .font(LibraryPalette.Font.interRegular(14))
                .foregroundStyle(LibraryPalette.textSecondary)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
