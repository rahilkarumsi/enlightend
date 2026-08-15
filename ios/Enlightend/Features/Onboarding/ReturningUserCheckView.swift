import SwiftUI

// Second screen of the onboarding flow: branches on whether this is a
// new or returning reader. Follows directly from GreetingView with
// the same typewriter effect on its own two lines, then the choice
// buttons fade in once typing finishes.
struct ReturningUserCheckView: View {
    let name: String
    let onNew: () -> Void
    let onReturning: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var typedLine1 = ""
    @State private var typedLine2 = ""
    @State private var showButtons = false

    private var line1: String { "Hi, \(name)." }
    private let line2 = "Have we met before?"

    var body: some View {
        ZStack {
            Theme.Colors.kajal.ignoresSafeArea()

            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Spacer().frame(height: Theme.Spacing.xl * 2)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(typedLine1)
                        .font(Theme.Font.title())
                        .foregroundStyle(Theme.Colors.paper.opacity(0.65))
                    Text(typedLine2)
                        .font(Theme.Font.title())
                        .foregroundStyle(Theme.Colors.paper)
                }
                .fixedSize(horizontal: false, vertical: true)

                if showButtons {
                    VStack(spacing: Theme.Spacing.sm) {
                        Button(action: onNew) {
                            Text("No, I'm new to enlightend")
                                .font(Theme.Font.body())
                                .frame(maxWidth: .infinity)
                        }
                        .frame(height: 50)
                        .background(Theme.Colors.maroon)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())

                        Button(action: onReturning) {
                            Text("Yes, sign in")
                                .font(Theme.Font.body())
                                .frame(maxWidth: .infinity)
                        }
                        .frame(height: 50)
                        .background(Theme.Colors.paper.opacity(0.08))
                        .foregroundStyle(Theme.Colors.paper)
                        .overlay(
                            Capsule().stroke(Theme.Colors.paper.opacity(0.16), lineWidth: 1)
                        )
                        .clipShape(Capsule())
                    }
                    .padding(.top, Theme.Spacing.sm)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
        .onAppear {
            if reduceMotion {
                showEverythingImmediately()
            } else {
                typeSequence()
            }
        }
    }

    private func showEverythingImmediately() {
        typedLine1 = line1
        typedLine2 = line2
        showButtons = true
    }

    private func typeSequence() {
        Task { @MainActor in
            for character in line1 {
                typedLine1.append(character)
                try? await Task.sleep(nanoseconds: 28_000_000)
            }
            try? await Task.sleep(nanoseconds: 350_000_000)
            for character in line2 {
                typedLine2.append(character)
                try? await Task.sleep(nanoseconds: 28_000_000)
            }
            try? await Task.sleep(nanoseconds: 300_000_000)
            withAnimation(.easeOut(duration: 0.4)) {
                showButtons = true
            }
        }
    }
}
