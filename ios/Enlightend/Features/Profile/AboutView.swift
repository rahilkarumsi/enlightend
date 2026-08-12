import SwiftUI

// Reached from ProfileView's "About enlightend" row, previously a dead
// tap. Static, but not generic marketing copy: the catalog numbers below
// are computed from the same [Story] array already fetched elsewhere in
// the Library feature, matching this app's own stated design principle
// (PRODUCT.md: "Editorial honesty over false authority") rather than an
// invented or stale-sounding statistic.
struct AboutView: View {
    let stories: [Story]

    private var writtenCount: Int {
        stories.filter { $0.contentStatus != .planned }.count
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                    mark
                    paragraphs
                    statusCard
                    versionLine
                }
                .padding(.top, 8)
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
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

    private var mark: some View {
        VStack(alignment: .leading, spacing: 6) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x4A3323), Color(hex: 0x2E2013)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                .frame(width: 52, height: 52)
                .overlay(DiyaIcon().frame(width: 22, height: 22))
                .padding(.bottom, 6)

            Text("enlightend")
                .font(LibraryPalette.Font.frauncesMedium(26))
                .foregroundStyle(LibraryPalette.textPrimary)
            Text("Hindu sacred stories, told in full")
                .font(LibraryPalette.Font.frauncesMediumItalic(13.5))
                .foregroundStyle(LibraryPalette.textMuted)
        }
        .padding(.bottom, 24)
    }

    private var paragraphs: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("enlightend is a chapter-based reading experience for the itihasa and the Puranas, built to feel like a well-set book rather than a reference site or a feed. Every written chapter pairs its narrative with a dedicated significance section — the dharmic and spiritual meaning, never optional, never folded into the story text.")
            Text("It's meant for readers reconnecting with stories they may only know in fragments, and just as much for anyone coming to this tradition with no background at all. Nothing here assumes you already know how the story goes.")
        }
        .font(LibraryPalette.Font.interRegular(14))
        .foregroundStyle(LibraryPalette.textSecondary)
        .lineSpacing(6)
        .padding(.bottom, 26)
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Where things stand")
                .font(LibraryPalette.Font.frauncesSemiBold(15))
                .foregroundStyle(LibraryPalette.accent)
            Text("\(writtenCount) of \(stories.count) catalogued stories are written so far, across six collections — the rest are shown muted as \"Coming soon\" throughout the library rather than hidden, so the full shape of the tradition stays visible while it's still being written.")
                .font(LibraryPalette.Font.interRegular(13.5))
                .foregroundStyle(LibraryPalette.textSecondary)
                .lineSpacing(5)
            Text("Every story here is a first draft, not yet checked against a scholarly edition. Sourcing and contested tellings are noted where they matter rather than smoothed away.")
                .font(LibraryPalette.Font.interRegular(13.5))
                .foregroundStyle(LibraryPalette.textSecondary)
                .lineSpacing(5)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LibraryPalette.bgCard)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.bottom, 20)
    }

    private var versionLine: some View {
        Text("Version \(appVersion)")
            .font(LibraryPalette.Font.interRegular(12))
            .foregroundStyle(LibraryPalette.textMuted)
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
