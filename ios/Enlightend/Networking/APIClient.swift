import Foundation

enum APIError: Error, LocalizedError {
    case server(status: Int, message: String)
    case decoding(Error)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .server(_, let message): return message
        case .decoding: return "Could not read the server's response."
        case .transport: return "Could not reach the server."
        }
    }
}

// Mirrors src/api.ts: JSON over HTTP, cookie-based session auth.
// URLSession.shared uses HTTPCookieStorage.shared by default, so the
// `enlightend_session` cookie set by POST /auth/login is stored and
// resent automatically on every later request to the same host — the
// native equivalent of the web client's `credentials: "include"`.
final class APIClient {
    static let shared = APIClient()

    // The Simulator shares the host Mac's network, so localhost
    // reaches the Express dev server directly. A physical device will
    // need the Mac's LAN IP instead — revisit when we get there.
    private let baseURL = URL(string: "http://localhost:3001/api")!

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        return d
    }()

    private let encoder = JSONEncoder()

    private func request(path: String, method: String, body: Data?) async throws -> Data {
        var req = URLRequest(url: baseURL.appendingPathComponent(path))
        req.httpMethod = method
        if let body {
            req.httpBody = body
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: req)
        } catch {
            throw APIError.transport(error)
        }
        guard let http = response as? HTTPURLResponse else {
            throw APIError.transport(URLError(.badServerResponse))
        }
        guard (200...299).contains(http.statusCode) else {
            let message = (try? decoder.decode(ErrorBody.self, from: data))?.error
                ?? "Request failed: \(http.statusCode)"
            throw APIError.server(status: http.statusCode, message: message)
        }
        return data
    }

    private struct ErrorBody: Decodable { let error: String? }

    private func get<T: Decodable>(_ path: String) async throws -> T {
        let data = try await request(path: path, method: "GET", body: nil)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }

    private func send<T: Decodable>(_ method: String, _ path: String, body: Encodable? = nil) async throws -> T {
        let bodyData = try body.map { try encoder.encode(AnyEncodable($0)) }
        let data = try await request(path: path, method: method, body: bodyData)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }

    // MARK: - Auth

    func me() async throws -> User {
        try await get("/auth/me")
    }

    struct LoginRequest: Encodable { let email: String; let password: String }
    func login(email: String, password: String) async throws -> User {
        let result: MeResponse = try await send(
            "POST", "/auth/login", body: LoginRequest(email: email, password: password)
        )
        return result.user
    }

    struct SignupRequest: Encodable { let email: String; let password: String; let displayName: String }
    func signup(email: String, password: String, displayName: String) async throws -> User {
        let result: MeResponse = try await send(
            "POST", "/auth/signup",
            body: SignupRequest(email: email, password: password, displayName: displayName)
        )
        return result.user
    }

    func logout() async throws {
        struct Ok: Decodable {}
        let _: Ok = try await send("POST", "/auth/logout")
    }

    // Two separate request shapes rather than one struct with optional
    // fields: Swift's JSONEncoder encodes a nil Optional as JSON `null`,
    // not an omitted key, and the server's PATCH /auth/me distinguishes
    // "field present" from "field absent" via `!== undefined` — a null
    // would read as present and, for displayName, get coerced to the
    // literal string "null". Keeping each update single-field sidesteps
    // that entirely.
    struct UpdateDisplayNameRequest: Encodable { let displayName: String }
    struct UpdateAvatarRequest: Encodable { let avatar: String }
    struct UpdateTextSizeRequest: Encodable { let textSize: TextSize }
    struct UpdateThemeRequest: Encodable { let theme: AppTheme }

    func updateDisplayName(_ displayName: String) async throws -> User {
        let result: MeResponse = try await send("PATCH", "/auth/me", body: UpdateDisplayNameRequest(displayName: displayName))
        return result.user
    }

    func updateAvatar(_ avatar: String) async throws -> User {
        let result: MeResponse = try await send("PATCH", "/auth/me", body: UpdateAvatarRequest(avatar: avatar))
        return result.user
    }

    func updateTextSize(_ textSize: TextSize) async throws -> User {
        let result: MeResponse = try await send("PATCH", "/auth/me", body: UpdateTextSizeRequest(textSize: textSize))
        return result.user
    }

    func updateProfile(theme: AppTheme) async throws -> User {
        let result: MeResponse = try await send("PATCH", "/auth/me", body: UpdateThemeRequest(theme: theme))
        return result.user
    }

    struct ChangePasswordRequest: Encodable { let currentPassword: String; let newPassword: String }

    func changePassword(current: String, new: String) async throws {
        let _: OkBody = try await send(
            "POST", "/auth/change-password",
            body: ChangePasswordRequest(currentPassword: current, newPassword: new)
        )
    }

    // MARK: - Stories

    func stories() async throws -> [Story] {
        try await get("/stories")
    }

    func story(id: String) async throws -> StoryDetail {
        try await get("/stories/\(id)")
    }

    func chapter(id: String) async throws -> Chapter {
        try await get("/chapters/\(id)")
    }

    func character(id: String) async throws -> CharacterDetail {
        try await get("/characters/\(id)")
    }

    struct ChapterIdBody: Encodable { let chapterId: String }
    struct OkBody: Decodable {}

    func markOpened(chapterId: String) async throws {
        let _: OkBody = try await send("POST", "/progress/opened", body: ChapterIdBody(chapterId: chapterId))
    }

    func markCompleted(chapterId: String) async throws {
        let _: OkBody = try await send("POST", "/progress/completed", body: ChapterIdBody(chapterId: chapterId))
    }

    // MARK: - Quizzes

    func quizzes() async throws -> [QuizSummary] {
        try await get("/quizzes")
    }

    func quiz(storyId: String) async throws -> QuizDetail {
        try await get("/quizzes/\(storyId)")
    }

    struct QuizAttemptBody: Encodable { let answers: [QuizAnswer] }

    func submitQuiz(storyId: String, answers: [QuizAnswer]) async throws -> QuizAttemptResult {
        try await send("POST", "/quizzes/\(storyId)/attempt", body: QuizAttemptBody(answers: answers))
    }

    // MARK: - Engagement flame

    struct FlameStatus: Decodable { let intensity: Double }

    func flame() async throws -> FlameStatus {
        try await get("/flame")
    }

    // MARK: - Chat

    struct ChatRequest: Encodable { let messages: [ChatMessage] }
    struct ChatResponse: Decodable { let message: ChatMessage }

    func chat(messages: [ChatMessage]) async throws -> ChatMessage {
        let result: ChatResponse = try await send("POST", "/chat", body: ChatRequest(messages: messages))
        return result.message
    }
}

// URLSession's JSONEncoder needs a concrete Encodable, but our `send`
// helper accepts any Encodable existential — this thin box lets a
// value of unknown concrete type still encode itself correctly.
private struct AnyEncodable: Encodable {
    private let encodeClosure: (Encoder) throws -> Void
    init(_ wrapped: Encodable) { self.encodeClosure = wrapped.encode }
    func encode(to encoder: Encoder) throws { try encodeClosure(encoder) }
}