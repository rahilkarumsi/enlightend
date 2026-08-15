import Foundation

enum ContentStatus: String, Codable {
    case planned
    case generated
    case reviewed
}

struct StoryProgress: Codable, Equatable {
    let totalChapters: Int
    let openedChapters: Int
    let completedChapters: Int
    let lastReadChapterId: String?
}

struct Story: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let epic: String
    let section: String
    let sourceAttribution: String
    let sequence: Int
    let description: String
    let contentStatus: ContentStatus
    let reviewFlag: String?
    let progress: StoryProgress
}
