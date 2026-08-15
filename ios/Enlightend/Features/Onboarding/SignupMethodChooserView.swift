import SwiftUI

// Third screen of the onboarding flow: how to create an account.
// Collapsed, it offers Apple / Phone / Email as the method. Choosing
// Email expands the email+password fields inline at the top of the
// same screen (mirroring the reference), demoting Apple/Phone below
// as still-dimmed alternatives rather than navigating to a separate
// screen.
//
// Apple and Phone are shown to match the reference layout but are
// visibly non-functional ("SOON" badge, dimmed, no tap action) — the
// backend only supports email/password today. Real Sign in with
// Apple needs Apple Developer entitlement configuration plus backend
// support for verifying identity tokens; phone auth needs an SMS
// provider. Both are their own future steps, not stubs to quietly
// wire up later.
struct SignupMethodChooserView: View {
    let displayName: String
    let onBack: () -> Void
    let onAlreadyHaveAccount: () -> Void
    let onSignupSucceeded: () -> Void

    @EnvironmentObject private var auth: AuthStore

    @State private var appeared = false
    @State private var showEmailForm = false
    @State private var email = ""
    @State private var password = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @FocusState private var emailFieldFocused: Bool

    private var trimmedEmail: String { email.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ZStack {
            Theme.Colors.kajal.ignoresSafeArea()

            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                backButton

                Spacer().frame(height: Theme.Spacing.xl)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Create an account")
                        .font(Theme.Font.headline())
                        .foregroundStyle(Theme.Colors.paper)
                    Text("Let's get you back to the library.")
                        .font(Theme.Font.bodySecondary())
                        .foregroundStyle(Theme.Colors.paper.opacity(0.65))
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(Theme.Font.bodySecondary())
                        .foregroundStyle(Theme.Colors.paper)
                        .padding(Theme.Spacing.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.Colors.maroon.opacity(0.35))
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                }

                VStack(spacing: Theme.Spacing.sm) {
                    if showEmailForm {
                        emailField
                        passwordField
                        continueButton
                        divider
                        comingSoonButton(icon: "phone.fill", title: "Continue with Phone")
                        comingSoonButton(icon: "apple.logo", title: "Continue with Apple")
                    } else {
                        comingSoonButton(icon: "apple.logo", title: "Continue with Apple")
                        divider
                        comingSoonButton(icon: "phone.fill", title: "Continue with Phone")
                        emailButton
                    }
                }
                .padding(.top, Theme.Spacing.sm)
                .opacity(isSubmitting ? 0.5 : 1)
                .disabled(isSubmitting)

                Button(action: onAlreadyHaveAccount) {
                    Text("Already have an account?")
                        .font(Theme.Font.bodySecondary())
                        .foregroundStyle(Theme.Colors.paper.opacity(0.7))
                        .frame(maxWidth: .infinity)
                }
                .padding(.top, Theme.Spacing.xs)
                .disabled(isSubmitting)

                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 8)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) {
                appeared = true
            }
        }
    }

    private var backButton: some View {
        Button {
            if showEmailForm {
                withAnimation(.easeOut(duration: 0.3)) { showEmailForm = false }
            } else {
                onBack()
            }
        } label: {
            Image(systemName: "chevron.left")
                .foregroundStyle(Theme.Colors.paper)
                .frame(width: 36, height: 36)
                .background(Theme.Colors.paper.opacity(0.1))
                .clipShape(Circle())
        }
        .disabled(isSubmitting)
    }

    private var emailField: some View {
        TextField("", text: $email, prompt: Text("Your Email").foregroundStyle(Theme.Colors.paper.opacity(0.4)))
            .focused($emailFieldFocused)
            .textContentType(.emailAddress)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .foregroundStyle(Theme.Colors.paper)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(height: 50)
            .background(Theme.Colors.paper.opacity(0.08))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Theme.Colors.paper.opacity(0.16), lineWidth: 1))
    }

    private var passwordField: some View {
        SecureField("", text: $password, prompt: Text("Your Password").foregroundStyle(Theme.Colors.paper.opacity(0.4)))
            .textContentType(.newPassword)
            .foregroundStyle(Theme.Colors.paper)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(height: 50)
            .background(Theme.Colors.paper.opacity(0.08))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Theme.Colors.paper.opacity(0.16), lineWidth: 1))
    }

    private var continueButton: some View {
        Button {
            Task { await submit() }
        } label: {
            if isSubmitting {
                ProgressView().tint(.white)
            } else {
                Text("Continue").font(Theme.Font.body())
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(Theme.Colors.maroon)
        .foregroundStyle(.white)
        .clipShape(Capsule())
        .disabled(trimmedEmail.isEmpty || password.isEmpty)
        .opacity(trimmedEmail.isEmpty || password.isEmpty ? 0.5 : 1)
    }

    private var emailButton: some View {
        Button {
            withAnimation(.easeOut(duration: 0.3)) { showEmailForm = true }
            emailFieldFocused = true
        } label: {
            HStack {
                Image(systemName: "envelope.fill")
                Text("Continue with Email").font(Theme.Font.body())
            }
            .frame(maxWidth: .infinity)
        }
        .frame(height: 50)
        .background(Theme.Colors.maroon)
        .foregroundStyle(.white)
        .clipShape(Capsule())
    }

    private var divider: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Rectangle().fill(Theme.Colors.paper.opacity(0.16)).frame(height: 1)
            Text("or")
                .font(Theme.Font.label())
                .foregroundStyle(Theme.Colors.paper.opacity(0.5))
            Rectangle().fill(Theme.Colors.paper.opacity(0.16)).frame(height: 1)
        }
        .padding(.vertical, 2)
    }

    private func comingSoonButton(icon: String, title: String) -> some View {
        HStack {
            Image(systemName: icon)
            Text(title).font(Theme.Font.body())
            Spacer()
            Text("SOON")
                .font(Theme.Font.label())
                .foregroundStyle(Theme.Colors.paper.opacity(0.4))
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(height: 50)
        .background(Theme.Colors.paper.opacity(0.08))
        .foregroundStyle(Theme.Colors.paper.opacity(0.45))
        .overlay(Capsule().stroke(Theme.Colors.paper.opacity(0.12), lineWidth: 1))
        .clipShape(Capsule())
    }

    private func submit() async {
        errorMessage = nil
        isSubmitting = true
        defer { isSubmitting = false }
        do {
            try await auth.signup(email: trimmedEmail, password: password, displayName: displayName)
            onSignupSucceeded()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
