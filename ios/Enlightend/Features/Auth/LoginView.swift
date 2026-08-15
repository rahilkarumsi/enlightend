import SwiftUI

// Mirrors src/pages/Login.tsx's shape (auth-card: Paper Raised, 12px
// radius, Hairline border, centered, ~25rem max width) closely enough
// for step one; the fuller field/error treatment from DESIGN.md's
// "Form Fields" section comes later.
struct LoginView: View {
    @EnvironmentObject private var auth: AuthStore
    @State private var email = ""
    @State private var password = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            Theme.Colors.paper.ignoresSafeArea()

            VStack(spacing: Theme.Spacing.md) {
                Text("enlightend")
                    .font(Theme.Font.headline())
                    .foregroundStyle(Theme.Colors.maroon)

                Text("Sign in to continue reading.")
                    .font(Theme.Font.bodySecondary())
                    .foregroundStyle(Theme.Colors.inkSoft)

                if let errorMessage {
                    Text(errorMessage)
                        .font(Theme.Font.bodySecondary())
                        .foregroundStyle(Theme.Colors.maroon)
                        .padding(Theme.Spacing.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.Colors.saffronWash)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("EMAIL").font(Theme.Font.label()).foregroundStyle(Theme.Colors.inkFaint)
                    TextField("", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(Theme.Spacing.xs)
                        .background(Theme.Colors.paper)
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.Radius.sm)
                                .stroke(Theme.Colors.hairline, lineWidth: 1)
                        )
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("PASSWORD").font(Theme.Font.label()).foregroundStyle(Theme.Colors.inkFaint)
                    SecureField("", text: $password)
                        .textContentType(.password)
                        .padding(Theme.Spacing.xs)
                        .background(Theme.Colors.paper)
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.Radius.sm)
                                .stroke(Theme.Colors.hairline, lineWidth: 1)
                        )
                }

                Button {
                    Task { await submit() }
                } label: {
                    if isSubmitting {
                        ProgressView().tint(.white)
                    } else {
                        Text("Sign in").font(Theme.Font.body())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.Colors.maroon)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                .disabled(isSubmitting || email.isEmpty || password.isEmpty)

                #if DEBUG
                Button {
                    Task { await skipForDev() }
                } label: {
                    Text("Skip (dev)").font(Theme.Font.bodySecondary())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.Colors.paperRaised)
                .foregroundStyle(Theme.Colors.maroon)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.sm)
                        .stroke(Theme.Colors.hairline, lineWidth: 1)
                )
                .disabled(isSubmitting)
                #endif
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.Colors.paperRaised)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Theme.Colors.hairline, lineWidth: 1)
            )
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }

    private func submit() async {
        errorMessage = nil
        isSubmitting = true
        defer { isSubmitting = false }
        do {
            try await auth.login(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    #if DEBUG
    // Dev convenience only — logs in with the fixed test account
    // created during step 1 verification, so local iteration doesn't
    // require typing credentials into the Simulator every launch.
    // Requires the local backend to actually have this account
    // seeded (POST /api/auth/signup email: ios-step1@enlightend.test,
    // password: TestPassword123! — already created once; re-run if
    // you reseed the database and lose it).
    private func skipForDev() async {
        errorMessage = nil
        isSubmitting = true
        defer { isSubmitting = false }
        do {
            try await auth.login(email: "ios-step1@enlightend.test", password: "TestPassword123!")
        } catch {
            errorMessage = "Skip failed — is the dev account seeded? (\(error.localizedDescription))"
        }
    }
    #endif
}
