import SwiftUI
import UIKit

struct SadhanaDetailView: View {
    let pathId: String

    @Environment(\.dismiss) private var dismiss
    @State private var path: SadhanaPath?
    @State private var isLoading = true

    init(pathId: String) {
        self.pathId = pathId
    }

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            if let path {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        topBar
                        metaSection(path).padding(.bottom, 20)
                        mandalaSection(path).padding(.bottom, 22)

                        if !path.isCompleted && path.currentDay <= path.days.count {
                            todayBanner(path).padding(.bottom, 24)
                        }

                        daysList(path).padding(.bottom, 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            } else if isLoading {
                ProgressView()
                    .tint(LibraryPalette.accent)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Text("Sadhana path not found")
                    .font(LibraryPalette.Font.interRegular(14))
                    .foregroundStyle(LibraryPalette.textMuted)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            if let fetched = try? await APIClient.shared.sadhanaPath(id: pathId) {
                path = fetched
            } else {
                path = SadhanaPath.fallbackPaths.first { $0.id == pathId }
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

    private func metaSection(_ path: SadhanaPath) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(path.mandalaSymbol)
                    .font(.system(size: 18))
                Text(path.theme.uppercased())
                    .font(LibraryPalette.Font.interSemiBold(10.5))
                    .tracking(0.8)
                    .foregroundStyle(LibraryPalette.accent)
                Text("· 7-DAY JOURNEY")
                    .font(LibraryPalette.Font.interRegular(10.5))
                    .foregroundStyle(LibraryPalette.textMuted)
            }

            Text(path.title)
                .font(LibraryPalette.Font.frauncesMedium(22))
                .foregroundStyle(LibraryPalette.textPrimary)

            Text(path.description)
                .font(LibraryPalette.Font.interRegular(13.5))
                .lineSpacing(4)
                .foregroundStyle(LibraryPalette.textSecondary)
        }
    }

    private func mandalaSection(_ path: SadhanaPath) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 6) {
                ForEach(path.days) { day in
                    let isCompleted = day.isCompleted == true
                    let isCurrent = !path.isCompleted && day.day == path.currentDay

                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(isCompleted ? LibraryPalette.accent : (isCurrent ? LibraryPalette.accent.opacity(0.15) : LibraryPalette.bgCardRaised))
                                .frame(width: 34, height: 34)
                                .overlay(
                                    Circle()
                                        .stroke(isCurrent ? LibraryPalette.accent : LibraryPalette.hairlineStrong, lineWidth: isCurrent ? 2 : 1)
                                )

                            if isCompleted {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(LibraryPalette.accentTextOn)
                            } else {
                                Text("\(day.day)")
                                    .font(LibraryPalette.Font.interSemiBold(12))
                                    .foregroundStyle(isCurrent ? LibraryPalette.accent : LibraryPalette.textMuted)
                            }
                        }

                        Text("Day \(day.day)")
                            .font(LibraryPalette.Font.interRegular(9.5))
                            .foregroundStyle(LibraryPalette.textMuted)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .background(LibraryPalette.bgCard)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func todayBanner(_ path: SadhanaPath) -> some View {
        let currentDayIdx = path.currentDay - 1
        guard currentDayIdx >= 0 && currentDayIdx < path.days.count else { return AnyView(EmptyView()) }
        let day = path.days[currentDayIdx]

        return AnyView(
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("RECOMMENDED FOR TODAY · DAY \(day.day)")
                        .font(LibraryPalette.Font.interSemiBold(10))
                        .tracking(0.8)
                        .foregroundStyle(LibraryPalette.accent)
                    Spacer()
                }

                Text(day.title)
                    .font(LibraryPalette.Font.frauncesSemiBold(16))
                    .foregroundStyle(LibraryPalette.textPrimary)

                Text("\(day.storyTitle) (\(day.epic))")
                    .font(LibraryPalette.Font.interRegular(12))
                    .foregroundStyle(LibraryPalette.textMuted)

                NavigationLink(value: LibraryRoute.chapter(id: day.chapterId)) {
                    HStack {
                        Spacer()
                        Text("Begin Day \(day.day) →")
                            .font(LibraryPalette.Font.interSemiBold(13))
                            .foregroundStyle(LibraryPalette.accentTextOn)
                        Spacer()
                    }
                    .padding(.vertical, 10)
                    .background(LibraryPalette.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .padding(16)
            .background(LibraryPalette.accent.opacity(0.08))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(LibraryPalette.accent.opacity(0.4), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        )
    }

    private func daysList(_ path: SadhanaPath) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("THE 7 CONTEMPLATIONS")
                .font(LibraryPalette.Font.interSemiBold(11))
                .tracking(1.0)
                .foregroundStyle(LibraryPalette.textMuted)
                .padding(.bottom, 2)

            ForEach(path.days) { day in
                dayCard(day)
            }
        }
    }

    private func dayCard(_ day: SadhanaDay) -> some View {
        let isCompleted = day.isCompleted == true

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(isCompleted ? "✓ Day \(day.day)" : "Day \(day.day)")
                    .font(LibraryPalette.Font.interSemiBold(11))
                    .foregroundStyle(LibraryPalette.accent)

                Text(day.epic.uppercased())
                    .font(LibraryPalette.Font.interRegular(10))
                    .tracking(0.6)
                    .foregroundStyle(LibraryPalette.textMuted)

                Spacer()

                NavigationLink(value: LibraryRoute.chapter(id: day.chapterId)) {
                    Text(isCompleted ? "Re-read" : "Read →")
                        .font(LibraryPalette.Font.interSemiBold(11.5))
                        .foregroundStyle(LibraryPalette.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(LibraryPalette.bgCardRaised)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(day.title)
                    .font(LibraryPalette.Font.frauncesSemiBold(15))
                    .foregroundStyle(LibraryPalette.textPrimary)

                Text("From: \(day.storyTitle)")
                    .font(LibraryPalette.Font.interRegular(12))
                    .foregroundStyle(LibraryPalette.textMuted)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("CONTEMPLATION")
                    .font(LibraryPalette.Font.interSemiBold(9.5))
                    .tracking(0.8)
                    .foregroundStyle(LibraryPalette.accent)

                Text("\"\(day.contemplationFocus)\"")
                    .font(LibraryPalette.Font.frauncesMediumItalic(12.5))
                    .lineSpacing(3)
                    .foregroundStyle(LibraryPalette.textSecondary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(LibraryPalette.bgCardRaised)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(LibraryPalette.hairline, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding(14)
        .background(LibraryPalette.bgCard)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .opacity(isCompleted ? 0.9 : 1.0)
    }
}
