import SwiftUI

// First screen of the new conversational onboarding flow (replaces the
// old single-form LoginView as the immediate signed-out screen). Two
// lines type themselves in character by character, then a name field
// and Continue button fade in below. The captured name carries forward
// into the signup step once that's built; for now `onContinue` is
// wired to whatever the next screen in this flow turns out to be.
//
// Lives on Kajal, like LaunchAnimationView — this is a brand-register
// moment, not the product register's Paper ground.
struct GreetingView: View {
    // Whether LaunchAnimationView's opaque overlay has finished
    // dissolving. This view mounts immediately underneath that overlay,
    // so starting the type sequence on its own `onAppear` let the first
    // line finish typing entirely out of sight — by the time the
    // overlay cleared, line 1 would already be complete and only line 2
    // would visibly type. Waiting for this flag keeps both lines typing
    // on-screen where they can actually be watched.
    let launchAnimationDone: Bool
    let onContinue: (String) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var nameFieldFocused: Bool

    @State private var typedLine1 = ""
    @State private var typedLine2 = ""
    @State private var showInput = false
    @State private var name = ""
    @State private var hasStartedTyping = false

    // Placeholder copy — adjust freely, this is a first draft in the
    // established brand voice (warm, unhurried, not an institution).
    private let line1 = "Let's get you connected to your culture."
    private let line2 = "First, what should I call you?"

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ZStack {
            Theme.Colors.kajal.ignoresSafeArea()

            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Spacer().frame(height: Theme.Spacing.xl)

                flameMark
                    .frame(maxWidth: .infinity)

                Spacer().frame(height: Theme.Spacing.md)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(typedLine1)
                        .font(Theme.Font.title())
                        .foregroundStyle(Theme.Colors.paper.opacity(0.65))
                    Text(typedLine2)
                        .font(Theme.Font.title())
                        .foregroundStyle(Theme.Colors.paper)
                }
                .fixedSize(horizontal: false, vertical: true)

                if showInput {
                    VStack(spacing: Theme.Spacing.sm) {
                        TextField("", text: $name)
                            .focused($nameFieldFocused)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .font(Theme.Font.body())
                            .foregroundStyle(Theme.Colors.paper)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .frame(height: 50)
                            .background(Theme.Colors.paper.opacity(0.08))
                            .clipShape(Capsule())
                            .overlay(
                                Capsule().stroke(Theme.Colors.paper.opacity(0.16), lineWidth: 1)
                            )

                        Button {
                            guard !trimmedName.isEmpty else { return }
                            onContinue(trimmedName)
                        } label: {
                            Text("Continue")
                                .font(Theme.Font.body())
                                .frame(maxWidth: .infinity)
                        }
                        .frame(height: 50)
                        .background(Theme.Colors.maroon)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                        .disabled(trimmedName.isEmpty)
                        .opacity(trimmedName.isEmpty ? 0.5 : 1)
                    }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
        .onAppear { startIfReady() }
        .onChange(of: launchAnimationDone) { startIfReady() }
    }

    private func startIfReady() {
        guard launchAnimationDone, !hasStartedTyping else { return }
        hasStartedTyping = true
        if reduceMotion {
            showEverythingImmediately()
        } else {
            typeSequence()
        }
    }

    private var flameMark: some View {
        ZStack {
            Circle()
                .fill(Theme.Colors.saffron.opacity(0.25))
                .frame(width: 140, height: 140)
                .blur(radius: 30)
            Image(systemName: "flame.fill")
                .font(.system(size: 44))
                .foregroundStyle(Theme.Colors.saffron)
        }
    }

    private func showEverythingImmediately() {
        typedLine1 = line1
        typedLine2 = line2
        showInput = true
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
                showInput = true
            }
            nameFieldFocused = true
        }
    }
}
