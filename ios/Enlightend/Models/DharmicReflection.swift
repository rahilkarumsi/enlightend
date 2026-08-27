import Foundation

public struct DharmicReflection: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let chapterId: String
    public let storyId: String
    public let prompt: String
    public let body: String
    public let createdAt: String
    public let updatedAt: String
    public let chapterTitle: String?
    public let chapterSequence: Int?
    public let storyTitle: String?
    public let epic: String?

    public init(
        id: String,
        chapterId: String,
        storyId: String,
        prompt: String,
        body: String,
        createdAt: String,
        updatedAt: String,
        chapterTitle: String? = nil,
        chapterSequence: Int? = nil,
        storyTitle: String? = nil,
        epic: String? = nil
    ) {
        self.id = id
        self.chapterId = chapterId
        self.storyId = storyId
        self.prompt = prompt
        self.body = body
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.chapterTitle = chapterTitle
        self.chapterSequence = chapterSequence
        self.storyTitle = storyTitle
        self.epic = epic
    }
}
