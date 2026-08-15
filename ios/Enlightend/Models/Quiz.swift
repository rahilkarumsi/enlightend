import Foundation

// Mirrors QuizSummary/QuizQuestion/QuizDetail/QuizAnswer/QuizAttemptResult
// from src/types/index.ts.
struct QuizSummary: Codable, Identifiable, Equatable {
    var id: String { storyId }
    let storyId: String
    let title: String
    let epic: String
    let section: String
    let sequence: Int
    let questionCount: Int
    let attemptsCount: Int
    let bestScore: Int?
    let bestTotal: Int?
    let lastAttemptAt: String?
}

struct QuizQuestion: Codable, Identifiable, Equatable {
    let id: String
    let sequence: Int
    let prompt: String
    let choices: [String]
    let correctIndex: Int
    let explanation: String
}

struct QuizDetail: Codable, Equatable {
    let storyId: String
    let title: String
    let epic: String
    let section: String
    let sourceAttribution: String
    let reviewFlag: String?
    let questions: [QuizQuestion]
    let attemptsCount: Int
    let bestScore: Int?
    let bestTotal: Int?
}

struct QuizAnswer: Encodable {
    let questionId: String
    let choiceIndex: Int
}

struct QuizAttemptResult: Codable, Equatable {
    let score: Int
    let total: Int
}
