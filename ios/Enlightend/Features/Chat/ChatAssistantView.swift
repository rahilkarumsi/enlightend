import SwiftUI

// The native counterpart to src/components/ChatWidget.tsx: a persistent
// floating toggle (the same 🪔 mark web uses) that opens a half-sheet for
// quick questions about the stories, characters, or the app itself. Hits
// the same POST /api/chat endpoint, grounded the same way (a compact
// catalog index plus any keyword-matched real chapter/character text —
// see server/chat.js) and answering from general knowledge otherwise,
// honestly caveated. Conversation history lives only in this view's own
// @State, the same way web's resets on a full page reload — closing the
// sheet and reopening it starts fresh.
struct ChatToggleButton: View {
    @State private var showChat = false

    var body: some View {
        Button {
            showChat = true
        } label: {
            Text("🪔")
                .font(.system(size: 22))
                .frame(width: 52, height: 52)
                .background(LibraryPalette.accent)
                .clipShape(Circle())
                .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ask enlightend a question")
        .padding(.trailing, 18)
        .padding(.bottom, 18)
        .sheet(isPresented: $showChat) {
            ChatAssistantSheet()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
}

private let prompts = [
    "Why does Hanuman forget his own strength?",
    "What's the difference between the Ramayana and the Mahabharata?",
    "Which stories are in the Devi collection?",
]

private struct ChatAssistantSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var messages: [ChatMessage] = []
    @State private var input = ""
    @State private var isSending = false
    @State private var errorMessage: String?
    @FocusState private var inputFocused: Bool

    private var canSend: Bool {
        !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSending
    }

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Divider().overlay(LibraryPalette.hairline)
                messageList
                Divider().overlay(LibraryPalette.hairline)
                inputRow
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                inputFocused = true
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Ask enlightend")
                .font(LibraryPalette.Font.frauncesMedium(17))
                .foregroundStyle(LibraryPalette.textPrimary)
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LibraryPalette.textSecondary)
                    .frame(width: 28, height: 28)
                    .background(LibraryPalette.bgCardRaised)
                    .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                    .clipShape(Circle())
            }
            .accessibilityLabel("Close")
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 12)
    }

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    if messages.isEmpty {
                        emptyState
                    }

                    ForEach(Array(messages.enumerated()), id: \.offset) { index, message in
                        bubble(message).id(index)
                    }

                    if isSending {
                        thinkingBubble.id("thinking")
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(LibraryPalette.Font.interRegular(12.5))
                            .foregroundStyle(LibraryPalette.textSecondary)
                            .padding(.horizontal, 2)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
            }
            .onChange(of: messages.count) {
                withAnimation(.easeOut(duration: 0.2)) {
                    proxy.scrollTo(messages.count - 1, anchor: .bottom)
                }
            }
            .onChange(of: isSending) {
                if isSending {
                    withAnimation(.easeOut(duration: 0.2)) {
                        proxy.scrollTo("thinking", anchor: .bottom)
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ask about a story, a character, or where to start. This will not remember what you have read, only what you type here.")
                .font(LibraryPalette.Font.interRegular(13.5))
                .foregroundStyle(LibraryPalette.textSecondary)
                .lineSpacing(4)

            FlowLayout(spacing: 8) {
                ForEach(prompts, id: \.self) { prompt in
                    Button {
                        send(prompt)
                    } label: {
                        Text(prompt)
                            .font(LibraryPalette.Font.interMedium(12.5))
                            .foregroundStyle(LibraryPalette.textPrimary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: 260, alignment: .leading)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(LibraryPalette.bgCardRaised)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.top, 4)
        .padding(.bottom, 4)
    }

    private func bubble(_ message: ChatMessage) -> some View {
        let isUser = message.role == "user"
        return HStack {
            if isUser { Spacer(minLength: 40) }
            Text(message.content)
                .font(LibraryPalette.Font.interRegular(14))
                .foregroundStyle(isUser ? LibraryPalette.accentTextOn : LibraryPalette.textPrimary)
                .lineSpacing(4)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(isUser ? LibraryPalette.accent : LibraryPalette.bgCard)
                .overlay {
                    if !isUser {
                        RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairline, lineWidth: 1)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 14))
            if !isUser { Spacer(minLength: 40) }
        }
    }

    private var thinkingBubble: some View {
        HStack {
            ThinkingDots()
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(LibraryPalette.bgCard)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairline, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            Spacer(minLength: 40)
        }
    }

    private var inputRow: some View {
        HStack(spacing: 10) {
            TextField("Ask a question…", text: $input, axis: .vertical)
                .font(LibraryPalette.Font.interRegular(14))
                .foregroundStyle(LibraryPalette.textPrimary)
                .tint(LibraryPalette.accent)
                .lineLimit(1...4)
                .focused($inputFocused)
                .onSubmit { send(input) }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(LibraryPalette.bgCardRaised)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Button {
                send(input)
            } label: {
                Text("Ask")
                    .font(LibraryPalette.Font.interSemiBold(14))
                    .foregroundStyle(LibraryPalette.accentTextOn)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(canSend ? LibraryPalette.accent : LibraryPalette.accentDim)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .disabled(!canSend)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func send(_ text: String) {
        let question = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty, !isSending else { return }

        messages.append(.user(question))
        input = ""
        isSending = true
        errorMessage = nil

        Task {
            do {
                let reply = try await APIClient.shared.chat(messages: messages)
                messages.append(reply)
            } catch {
                errorMessage = error.localizedDescription
            }
            isSending = false
        }
    }
}

private struct ThinkingDots: View {
    @State private var animate = false

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(LibraryPalette.textMuted)
                    .frame(width: 6, height: 6)
                    .scaleEffect(animate ? 1 : 0.5)
                    .opacity(animate ? 1 : 0.4)
                    .animation(
                        .easeInOut(duration: 0.6).repeatForever(autoreverses: true).delay(Double(i) * 0.15),
                        value: animate
                    )
            }
        }
        .onAppear { animate = true }
    }
}
