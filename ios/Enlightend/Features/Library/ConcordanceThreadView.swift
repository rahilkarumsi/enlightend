import SwiftUI

public struct ConcordanceThreadView: View {
    public let thread: ConcordanceThread
    public let currentStoryId: String?

    public init(thread: ConcordanceThread, currentStoryId: String? = nil) {
        self.thread = thread
        self.currentStoryId = currentStoryId
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(thread.category.uppercased())
                            .font(LibraryPalette.Font.interSemiBold(10))
                            .tracking(0.8)
                            .foregroundStyle(LibraryPalette.accent)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(LibraryPalette.accent.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 4))

                        Text(thread.sanskrit)
                            .font(.system(size: 12, weight: .medium, design: .serif))
                            .foregroundStyle(LibraryPalette.accent)
                    }

                    Text(thread.title)
                        .font(LibraryPalette.Font.frauncesSemiBold(16))
                        .foregroundStyle(LibraryPalette.textPrimary)
                }

                Spacer()
            }

            Text(thread.description)
                .font(LibraryPalette.Font.interRegular(13))
                .lineSpacing(3)
                .foregroundStyle(LibraryPalette.textSecondary)

            // 3-Stage Timeline
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(thread.stages.enumerated()), id: \.offset) { idx, stage in
                    let isCurrent = currentStoryId == stage.storyId

                    HStack(alignment: .top, spacing: 12) {
                        VStack(spacing: 0) {
                            Circle()
                                .fill(isCurrent ? LibraryPalette.accent : LibraryPalette.hairlineStrong)
                                .frame(width: 10, height: 10)
                                .padding(.top, 4)

                            if idx < thread.stages.count - 1 {
                                Rectangle()
                                    .fill(LibraryPalette.hairline)
                                    .frame(width: 1.5)
                                    .frame(minHeight: 38)
                            }
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(stage.stage.uppercased())
                                .font(LibraryPalette.Font.interSemiBold(9.5))
                                .tracking(0.6)
                                .foregroundStyle(LibraryPalette.accent)

                            NavigationLink(value: LibraryRoute.story(id: stage.storyId)) {
                                Text("\(stage.storyTitle) (\(stage.epic))")
                                    .font(LibraryPalette.Font.frauncesMedium(13.5))
                                    .foregroundStyle(isCurrent ? LibraryPalette.accent : LibraryPalette.textPrimary)
                            }
                            .buttonStyle(.plain)

                            Text(stage.summary)
                                .font(LibraryPalette.Font.interRegular(11.5))
                                .lineSpacing(2)
                                .foregroundStyle(LibraryPalette.textMuted)
                        }
                        .padding(.bottom, idx < thread.stages.count - 1 ? 12 : 0)
                    }
                }
            }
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
