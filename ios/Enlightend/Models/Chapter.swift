import Foundation

struct ChapterListItem: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let sequence: Int
    let opened: Bool
    let completed: Bool
}

// Mirrors StoryDetail (extends Story with chapters + characters) from
// src/types/index.ts.
struct StoryDetail: Codable, Identifiable, Equatable {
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
    let chapters: [ChapterListItem]
    let characters: [Character]
}

struct ChapterNeighbor: Codable, Equatable {
    let id: String
    let title: String
}

// Mirrors Chapter.story (Omit<Story, "progress">) from the web types.
struct ChapterStoryRef: Codable, Equatable {
    let id: String
    let title: String
    let epic: String
    let section: String
    let sourceAttribution: String
    let sequence: Int
    let description: String
    let contentStatus: ContentStatus
    let reviewFlag: String?
}

struct Chapter: Codable, Identifiable, Equatable {
    let id: String
    let storyId: String
    let title: String
    let sequence: Int
    let recap: String?
    let body: String
    let significance: String
    let story: ChapterStoryRef
    let prev: ChapterNeighbor?
    let next: ChapterNeighbor?
    let characters: [CharacterRef]
}
