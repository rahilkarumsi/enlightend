import SwiftUI

// "My journey": the profile screen reached from the diya circle in
// LibraryHubView's header. Matches a user-provided HTML mockup exactly
// (LibraryPalette, Fraunces/Inter, stat cards, per-epic lamp tracks,
// plain-divider account list) using real data throughout — actual
// display name/join date from the signed-in User, and actual reading
// progress computed from the same [Story] array LibraryHubView already
// fetched, not placeholder numbers.
//
// Account details, Notifications, and About enlightend (plus the header
// gear, which opens the same Account details screen) now push real
// destinations — see AccountDetailsView, NotificationsView, AboutView.
struct ProfileView: View {
    let stories: [Story]
    let flameIntensity: Double

    @EnvironmentObject private var auth: AuthStore
    @Environment(\.dismiss) private var dismiss
    @State private var isSigningOut = false

    private var user: User? {
        if case .signedIn(let u) = auth.status { return u }
        return nil
    }

    private var memberSinceText: String {
        guard let user else { return "" }
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let date = isoFormatter.date(from: user.createdAt)
            ?? ISO8601DateFormatter().date(from: user.createdAt)
        guard let date else { return "" }
        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMMM"
        return "On the path since \(monthFormatter.string(from: date))"
    }

    private struct EpicProgress: Identifiable {
        var id: String { epic }
        let epic: String
        let written: Int
        let completed: Int
    }

    private var epicProgress: [EpicProgress] {
        var order: [String] = []
        var written: [String: Int] = [:]
        var completed: [String: Int] = [:]
        for story in stories {
            if written[story.epic] == nil {
                written[story.epic] = 0
                completed[story.epic] = 0
                order.append(story.epic)
            }
            guard story.contentStatus != .planned else { continue }
            written[story.epic]! += 1
            let p = story.progress
            if p.totalChapters > 0 && p.completedChapters >= p.totalChapters {
                completed[story.epic]! += 1
            }
        }
        return order
            .map { EpicProgress(epic: $0, written: written[$0] ?? 0, completed: completed[$0] ?? 0) }
            .filter { $0.written > 0 }
    }

    private var storiesReadCount: Int {
        stories.filter { $0.progress.totalChapters > 0 && $0.progress.completedChapters >= $0.progress.totalChapters }.count
    }

    private var epicsBegunCount: Int {
        Set(stories.filter { $0.progress.openedChapters > 0 }.map(\.epic)).count
    }

    private var kandasCompleteCount: Int {
        struct Key: Hashable { let epic: String; let section: String }
        var written: [Key: Int] = [:]
        var completed: [Key: Int] = [:]
        for story in stories {
            let key = Key(epic: story.epic, section: story.section)
            guard story.contentStatus != .planned else { continue }
            written[key, default: 0] += 1
            let p = story.progress
            if p.totalChapters > 0 && p.completedChapters >= p.totalChapters {
                completed[key, default: 0] += 1
            }
        }
        return written.keys.filter { (completed[$0] ?? 0) > 0 && completed[$0] == written[$0] }.count
    }

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                    identity
                    statRow.padding(.bottom, 26)

                    sectionLabel("Your progress")
                    VStack(spacing: 0) {
                        ForEach(epicProgress) { progress in
                            journeyItem(progress)
                        }
                    }

                    accountSection.padding(.top, 28)
                }
                .padding(.top, 8)
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var topBar: some View {
        HStack(alignment: .center, spacing: 14) {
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
            Text("My journey")
                .font(LibraryPalette.Font.frauncesMedium(17))
                .foregroundStyle(LibraryPalette.textPrimary)
            Spacer()
            NavigationLink(value: LibraryRoute.accountDetails) {
                Circle()
                    .fill(LibraryPalette.bgCardRaised)
                    .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "gearshape")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(LibraryPalette.textPrimary)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 16)
        .padding(.bottom, 4)
    }

    private var identity: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x4A3323), Color(hex: 0x2E2013)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                .frame(width: 60, height: 60)
                .overlay(EngagementFlame(size: 26, intensity: flameIntensity))

            VStack(alignment: .leading, spacing: 2) {
                Text(user?.displayName ?? "")
                    .font(LibraryPalette.Font.frauncesMedium(19))
                    .foregroundStyle(LibraryPalette.textPrimary)
                Text(memberSinceText)
                    .font(LibraryPalette.Font.frauncesMediumItalic(12.5))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
        }
        .padding(.bottom, 22)
    }

    private var statRow: some View {
        HStack(spacing: 10) {
            statCard(value: storiesReadCount, label: "Stories read")
            statCard(value: epicsBegunCount, label: "Epics begun")
            statCard(value: kandasCompleteCount, label: "Kandas complete")
        }
    }

    private func statCard(value: Int, label: String) -> some View {
        VStack(spacing: 3) {
            Text("\(value)")
                .font(LibraryPalette.Font.frauncesMedium(22))
                .foregroundStyle(LibraryPalette.accent)
            Text(label.uppercased())
                .font(LibraryPalette.Font.interRegular(10.5))
                .tracking(0.5)
                .foregroundStyle(LibraryPalette.textMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
        .background(LibraryPalette.bgCardRaised)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(LibraryPalette.Font.interSemiBold(11))
            .tracking(1.2)
            .foregroundStyle(LibraryPalette.textMuted)
            .padding(.bottom, 12)
    }

    private func journeyItem(_ progress: EpicProgress) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(progress.epic)
                .font(LibraryPalette.Font.frauncesMedium(15))
                .foregroundStyle(LibraryPalette.textPrimary)
                .padding(.bottom, 6)

            FlowLayout(spacing: 3) {
                ForEach(0..<progress.written, id: \.self) { i in
                    Circle()
                        .fill(i < progress.completed ? LibraryPalette.lampLit : LibraryPalette.lampUnlit)
                        .frame(width: 6, height: 6)
                }
            }
            .padding(.bottom, 4)

            Text(progress.completed == 0 ? "Not yet begun" : "\(progress.completed) of \(progress.written) stories")
                .font(LibraryPalette.Font.interRegular(11))
                .foregroundStyle(LibraryPalette.textMuted)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) {
            if progress.epic != epicProgress.last?.epic {
                Rectangle().fill(LibraryPalette.hairline).frame(height: 1)
            }
        }
    }

    private var accountSection: some View {
            VStack(alignment: .leading, spacing: 0) {
                sectionLabel("Spiritual Practice")
                accountLinkRow(icon: "book.pages", text: "Spiritual journal", route: .journal)
                accountLinkRow(icon: "flame", text: "Thematic sadhana paths", route: .sadhanaPaths)
                sectionLabel("Account").padding(.top, 16)
                accountLinkRow(icon: "person.crop.circle", text: "Account details", route: .accountDetails)
                accountLinkRow(icon: "bell", text: "Notifications", route: .notifications)
                accountLinkRow(icon: "info.circle", text: "About enlightend", route: .about)
                accountLinkRow(icon: "sparkles", text: "Restart app tour", route: .tour)
                accountActionRow(icon: "arrow.right.to.line", text: "Sign out", muted: true, isLast: true) {
                    guard !isSigningOut else { return }
                    isSigningOut = true
                    Task {
                        await auth.logout()
                    }
                }
            }
        }

    private func accountLinkRow(icon: String, text: String, route: LibraryRoute) -> some View {
        NavigationLink(value: route) {
            accountRowLabel(icon: icon, text: text, muted: false, isLast: false)
        }
        .buttonStyle(.plain)
    }

    private func accountActionRow(
        icon: String, text: String, muted: Bool, isLast: Bool = false, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            accountRowLabel(icon: icon, text: text, muted: muted, isLast: isLast)
        }
        .buttonStyle(.plain)
    }

    private func accountRowLabel(icon: String, text: String, muted: Bool, isLast: Bool) -> some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 9)
                .fill(LibraryPalette.bgCardRaised)
                .frame(width: 30, height: 30)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(LibraryPalette.textPrimary)
                )
            Text(text)
                .font(LibraryPalette.Font.interRegular(14))
                .foregroundStyle(muted ? LibraryPalette.textSecondary : LibraryPalette.textPrimary)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) {
            if !isLast {
                Rectangle().fill(LibraryPalette.hairline).frame(height: 1)
            }
        }
    }
}
