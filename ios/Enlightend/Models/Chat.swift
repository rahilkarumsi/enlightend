import Foundation

// Mirrors the wire shape server/chat.js and POST /api/chat expect and
// return exactly: { role, content }, nothing else. The client holds the
// whole conversation and resends it every turn (see ChatAssistantView) —
// there's no server-side history, so this struct never needs an id field;
// SwiftUI identifies rows by array index, the same way ChatWidget.tsx
// keys its bubbles by index rather than a message id.
struct ChatMessage: Codable, Equatable {
    let role: String
    let content: String

    static func user(_ content: String) -> ChatMessage { ChatMessage(role: "user", content: content) }
}
