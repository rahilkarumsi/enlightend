import Foundation

struct CharacterRef: Codable, Identifiable, Equatable, Hashable {
    let id: String
    let name: String
    let aliases: [String]
}

// A single labeled connection to another character — "his father",
// "her greatest devotee" — as authored in server/content/characters.js.
// `as` is a Swift reserved word, so it's decoded into `label`.
struct CharacterRelation: Codable, Identifiable, Equatable, Hashable {
    let id: String
    let label: String
    let kind: String

    enum CodingKeys: String, CodingKey {
        case id
        case label = "as"
        case kind
    }
}

struct Character: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let aliases: [String]
    let role: String
    let dharma: String
    let bio: String
    let relations: [CharacterRelation]
}

// A related character enriched with the relationship label/kind, as
// seen from the character whose page this is on — returned by
// GET /characters/:id as `relatedCharacters`.
struct RelatedCharacter: Codable, Identifiable, Equatable, Hashable {
    let id: String
    let name: String
    let label: String
    let kind: String

    enum CodingKeys: String, CodingKey {
        case id, name, kind
        case label = "as"
    }
}

// A story a character appears in, across every collection — including
// ones not yet written (contentStatus == .planned). Mirrors toStory()
// in server/index.js, which omits `progress`: this is a catalog
// appearance, not a reading-progress record.
struct CharacterStoryAppearance: Codable, Identifiable, Equatable {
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

// Mirrors the GET /characters/:id response: the character plus every
// story it appears in and its labeled relations to other characters.
struct CharacterDetail: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let aliases: [String]
    let role: String
    let dharma: String
    let bio: String
    let relations: [CharacterRelation]
    let stories: [CharacterStoryAppearance]
    let relatedCharacters: [RelatedCharacter]
}
