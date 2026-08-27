import SwiftUI

struct SadhanaListView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var paths: [SadhanaPath] = SadhanaPath.fallbackPaths
    @State private var isLoading = true

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                    headerText.padding(.bottom, 22)

                    VStack(spacing: 16) {
                        ForEach(paths) { path in
                            NavigationLink(value: LibraryRoute.sadhana(id: path.id)) {
                                pathCard(path)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            if let remotePaths = try? await APIClient.shared.sadhanaPaths() {
                paths = remotePaths
            }
            isLoading = false
        }
    }

    private var topBar: some View {
        HStack(alignment: .center, spacing: 14) {
            Button {
                dismiss()
            } label: {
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
            .buttonStyle(.plain)

            Spacer()
        }
        .padding(.vertical, 16)
    }

    private var headerText: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                DiyaFlame()
                    .fill(LibraryPalette.accent)
                    .frame(width: 11, height: 11)
                Text("GUIDED READING PATHS")
                    .font(LibraryPalette.Font.interSemiBold(11))
                    .tracking(1.0)
                    .foregroundStyle(LibraryPalette.accent)
            }

            Text("Thematic Sadhana")
                .font(LibraryPalette.Font.frauncesMedium(24))
                .foregroundStyle(LibraryPalette.textPrimary)

            Text("7-day contemplative reading journeys connecting sacred stories across epics into cohesive daily inquiries.")
                .font(LibraryPalette.Font.interRegular(13.5))
                .lineSpacing(4)
                .foregroundStyle(LibraryPalette.textSecondary)
        }
    }

    private func pathCard(_ path: SadhanaPath) -> some View {
        let percent = Double(path.completedDays) / Double(path.durationDays)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(path.mandalaSymbol)
                    .font(.system(size: 20))
                Text(path.theme.uppercased())
                    .font(LibraryPalette.Font.interSemiBold(10))
                    .tracking(0.8)
                    .foregroundStyle(LibraryPalette.accent)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(LibraryPalette.accent.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 5))

                Spacer()

                Text(path.isCompleted ? "Completed" : "\(path.completedDays)/\(path.durationDays) days")
                    .font(LibraryPalette.Font.interRegular(11.5))
                    .foregroundStyle(LibraryPalette.textMuted)
            }

            Text(path.title)
                .font(LibraryPalette.Font.frauncesSemiBold(17))
                .foregroundStyle(LibraryPalette.textPrimary)

            Text(path.subtitle)
                .font(LibraryPalette.Font.interRegular(13))
                .lineSpacing(3)
                .foregroundStyle(LibraryPalette.textSecondary)

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(LibraryPalette.hairline)
                        .frame(height: 5)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(LibraryPalette.accent)
                        .frame(width: max(0, geo.size.width * CGFloat(percent)), height: 5)
                }
            }
            .frame(height: 5)
            .padding(.top, 4)
        }
        .padding(16)
        .background(LibraryPalette.bgCard)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
