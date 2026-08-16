import SwiftUI

// Native counterpart to the "Avatar" / "Appearance" / "Name" / "Change
// password" sections of src/pages/Profile.tsx. Reached from ProfileView's
// "Account details" row and its header gear — previously both dead taps.
// Genuinely wired to the same PATCH /api/auth/me and POST
// /api/auth/change-password endpoints the web app already uses; no new
// backend work needed.
private let avatarOptions = ["🪔", "🕉️", "🙏", "📿", "🌸", "🦚", "🐚", "🌙"]

struct AccountDetailsView: View {
    @EnvironmentObject private var auth: AuthStore

    @State private var displayName = ""
    @State private var nameLoaded = false
    @State private var nameStatus: FieldStatus = .idle
    @State private var avatarSaving = false

    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var passwordError: String?
    @State private var passwordStatus: FieldStatus = .idle

    private enum FieldStatus: Equatable { case idle, saving, saved, error }

    private var user: User? {
        if case .signedIn(let u) = auth.status { return u }
        return nil
    }

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                    if let user {
                        identity(user)
                        avatarSection(user)
                        appearanceSection(user)
                        nameSection(user)
                        passwordSection
                    }
                }
                .padding(.top, 8)
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            guard !nameLoaded, let user else { return }
            displayName = user.displayName
            nameLoaded = true
        }
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            BackButton()
            Text("My journey")
                .font(LibraryPalette.Font.frauncesRegular(15.5))
                .foregroundStyle(LibraryPalette.textSecondary)
            Spacer()
        }
        .padding(.vertical, 16)
    }

    private func identity(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Account details")
                .font(LibraryPalette.Font.frauncesMedium(26))
                .foregroundStyle(LibraryPalette.textPrimary)
            Text(user.email)
                .font(LibraryPalette.Font.interRegular(13))
                .foregroundStyle(LibraryPalette.textMuted)
        }
        .padding(.bottom, 6)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(LibraryPalette.Font.interSemiBold(11))
            .tracking(1.2)
            .foregroundStyle(LibraryPalette.textMuted)
    }

    private func avatarSection(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Avatar")
            FlowLayout(spacing: 10) {
                ForEach(avatarOptions, id: \.self) { avatar in
                    let selected = avatar == user.avatar
                    Button {
                        pickAvatar(avatar)
                    } label: {
                        Text(avatar)
                            .font(.system(size: 21))
                            .frame(width: 46, height: 46)
                            .background(LibraryPalette.bgCardRaised)
                            .overlay(
                                Circle().stroke(
                                    selected ? LibraryPalette.accent : LibraryPalette.hairlineStrong,
                                    lineWidth: selected ? 2 : 1
                                )
                            )
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(avatarSaving)
                    .opacity(avatarSaving && !selected ? 0.5 : 1)
                }
            }
        }
        .padding(.top, 28)
    }

    private func pickAvatar(_ avatar: String) {
        guard let user, avatar != user.avatar, !avatarSaving else { return }
        avatarSaving = true
        Task {
            try? await auth.updateAvatar(avatar)
            avatarSaving = false
        }
    }

    // Matches web's Profile.tsx "Appearance" section: a label + one-line
    // description on the left, a track-and-thumb switch on the right.
    // `LibraryPalette.isDark` flips immediately so every LibraryPalette
    // color updates on this render pass — no waiting on the network
    // call below — while that call persists the choice per-account, the
    // same way AppTour's own preview toggle (step 5) works.
    private func appearanceSection(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Appearance")
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Dark mode")
                        .font(LibraryPalette.Font.interSemiBold(14))
                        .foregroundStyle(LibraryPalette.textPrimary)
                    Text("Read by lamp-light instead of paper.")
                        .font(LibraryPalette.Font.interRegular(12.5))
                        .foregroundStyle(LibraryPalette.textMuted)
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { user.theme == .dark },
                    set: { newValue in
                        LibraryPalette.isDark = newValue
                        Task { try? await auth.updateProfile(theme: newValue ? .dark : .light) }
                    }
                ))
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(LibraryPalette.accent)
            }
            .padding(16)
            .background(LibraryPalette.bgCardRaised)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(.top, 28)
    }

    private func nameSection(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Name")
            HStack(spacing: 10) {
                TextField("Display name", text: $displayName)
                    .font(LibraryPalette.Font.interRegular(14))
                    .foregroundStyle(LibraryPalette.textPrimary)
                    .tint(LibraryPalette.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(LibraryPalette.bgCardRaised)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .onChange(of: displayName) { nameStatus = .idle }

                Button {
                    saveDisplayName(currentName: user.displayName)
                } label: {
                    Text("Save")
                        .font(LibraryPalette.Font.interSemiBold(13.5))
                        .foregroundStyle(LibraryPalette.textPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 11)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .disabled(
                    displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        || displayName == user.displayName || nameStatus == .saving
                )
            }
            if nameStatus == .saved {
                Text("Saved.")
                    .font(LibraryPalette.Font.interRegular(12))
                    .foregroundStyle(LibraryPalette.textMuted)
            } else if nameStatus == .error {
                Text("Couldn't save. Try again.")
                    .font(LibraryPalette.Font.interRegular(12))
                    .foregroundStyle(LibraryPalette.textSecondary)
            }
        }
        .padding(.top, 28)
    }

    private func saveDisplayName(currentName: String) {
        let trimmed = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != currentName else { return }
        nameStatus = .saving
        Task {
            do {
                try await auth.updateDisplayName(trimmed)
                nameStatus = .saved
            } catch {
                nameStatus = .error
            }
        }
    }

    private var passwordSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Change password")

            if let passwordError {
                Text(passwordError)
                    .font(LibraryPalette.Font.interRegular(12.5))
                    .foregroundStyle(LibraryPalette.textSecondary)
            }

            secureField("Current password", text: $currentPassword)
            secureField("New password", text: $newPassword)
            secureField("Confirm new password", text: $confirmPassword)

            Button {
                submitPasswordChange()
            } label: {
                Text(passwordStatus == .saving ? "Updating…" : "Update password")
                    .font(LibraryPalette.Font.interSemiBold(13.5))
                    .foregroundStyle(LibraryPalette.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(passwordStatus == .saving)
            .padding(.top, 4)

            if passwordStatus == .saved {
                Text("Password updated.")
                    .font(LibraryPalette.Font.interRegular(12))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
        }
        .padding(.top, 28)
    }

    private func secureField(_ placeholder: String, text: Binding<String>) -> some View {
        SecureField(placeholder, text: text)
            .font(LibraryPalette.Font.interRegular(14))
            .foregroundStyle(LibraryPalette.textPrimary)
            .tint(LibraryPalette.accent)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(LibraryPalette.bgCardRaised)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func submitPasswordChange() {
        passwordError = nil
        guard newPassword.count >= 8 else {
            passwordError = "New password must be at least 8 characters."
            return
        }
        guard newPassword == confirmPassword else {
            passwordError = "New passwords don't match."
            return
        }
        passwordStatus = .saving
        Task {
            do {
                try await auth.changePassword(current: currentPassword, new: newPassword)
                currentPassword = ""
                newPassword = ""
                confirmPassword = ""
                passwordStatus = .saved
            } catch {
                passwordError = error.localizedDescription
                passwordStatus = .idle
            }
        }
    }
}

private struct BackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button { dismiss() } label: {
            Circle()
                .fill(LibraryPalette.bgCardRaised)
                .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                .frame(width: 32, height: 32)
                .overlay(
                    Image(systemName: "chevron.left")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(LibraryPalette.textPrimary)
                )
        }
    }
}
