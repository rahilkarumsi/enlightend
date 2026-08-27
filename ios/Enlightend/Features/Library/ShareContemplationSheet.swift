import SwiftUI
import UIKit

public struct ContemplationCardData {
    public let title: String
    public let source: String?
    public let devanagari: String?
    public let iast: String?
    public let quote: String
    public let storyTitle: String?

    public init(
        title: String,
        source: String? = nil,
        devanagari: String? = nil,
        iast: String? = nil,
        quote: String,
        storyTitle: String? = nil
    ) {
        self.title = title
        self.source = source
        self.devanagari = devanagari
        self.iast = iast
        self.quote = quote
        self.storyTitle = storyTitle
    }
}

public struct ShareContemplationSheet: View {
    public let data: ContemplationCardData
    @Environment(\.dismiss) private var dismiss
    @State private var isSanctuary = true

    public init(data: ContemplationCardData) {
        self.data = data
    }

    public var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Share Contemplation")
                            .font(LibraryPalette.Font.frauncesMedium(18))
                            .foregroundStyle(LibraryPalette.textPrimary)
                        Text("Export high-resolution dharmic card")
                            .font(LibraryPalette.Font.interRegular(12))
                            .foregroundStyle(LibraryPalette.textMuted)
                    }

                    Spacer()

                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(LibraryPalette.textMuted)
                            .frame(width: 28, height: 28)
                            .background(LibraryPalette.bgCard)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(LibraryPalette.hairline, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                // Theme selector
                HStack(spacing: 8) {
                    themeButton(label: "Sanctuary Night", active: isSanctuary) {
                        isSanctuary = true
                    }
                    themeButton(label: "Temple Parchment", active: !isSanctuary) {
                        isSanctuary = false
                    }
                }
                .padding(.horizontal, 20)

                // Visual Card Preview
                ScrollView {
                    cardView
                        .padding(20)
                }

                // Action Button
                Button {
                    shareCardImage()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 13, weight: .semibold))
                        Text("Share or Save Image")
                            .font(LibraryPalette.Font.interSemiBold(14))
                    }
                    .foregroundStyle(LibraryPalette.accentTextOn)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(LibraryPalette.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
    }

    private func themeButton(label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            Text(label)
                .font(LibraryPalette.Font.interSemiBold(12))
                .foregroundStyle(active ? LibraryPalette.accentTextOn : LibraryPalette.textMuted)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(active ? LibraryPalette.accent : LibraryPalette.bgCardRaised)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(active ? LibraryPalette.accent : LibraryPalette.hairlineStrong, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    private var cardView: some View {
        let bg = isSanctuary ? Color(hex: 0x17110B) : Color(hex: 0xFAF6EE)
        let border = isSanctuary ? LibraryPalette.accent : Color(hex: 0x7A2E2E)
        let textPrimary = isSanctuary ? Color(hex: 0xF3EDE2) : Color(hex: 0x17110B)
        let textSecondary = isSanctuary ? Color(hex: 0xCBBFAE) : Color(hex: 0x5A4D41)

        return VStack(spacing: 16) {
            // Card Brand Header
            HStack(spacing: 6) {
                DiyaFlame()
                    .fill(LibraryPalette.accent)
                    .frame(width: 12, height: 12)
                Text("ENLIGHTEND")
                    .font(LibraryPalette.Font.interSemiBold(11))
                    .tracking(2.0)
                    .foregroundStyle(LibraryPalette.accent)
            }

            Text("Hindu Sacred Stories, Told in Full")
                .font(LibraryPalette.Font.frauncesMediumItalic(12))
                .foregroundStyle(textSecondary)

            Rectangle()
                .fill(LibraryPalette.accent.opacity(0.3))
                .frame(height: 1)
                .padding(.horizontal, 20)

            if let src = data.source {
                Text(src.uppercased())
                    .font(LibraryPalette.Font.interSemiBold(10))
                    .tracking(1.0)
                    .foregroundStyle(LibraryPalette.accent)
            }

            Text(data.title)
                .font(LibraryPalette.Font.frauncesMedium(18))
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)

            if let dev = data.devanagari {
                Text(dev)
                    .font(.system(size: 16, weight: .medium, design: .serif))
                    .lineSpacing(5)
                    .foregroundStyle(LibraryPalette.accent)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
            }

            if let iast = data.iast {
                Text(iast)
                    .font(LibraryPalette.Font.frauncesMediumItalic(12.5))
                    .lineSpacing(4)
                    .foregroundStyle(textSecondary)
                    .multilineTextAlignment(.center)
            }

            Text("\"\(data.quote)\"")
                .font(LibraryPalette.Font.interRegular(14))
                .lineSpacing(5)
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 10)

            if let story = data.storyTitle {
                Text("— From: \(story)")
                    .font(LibraryPalette.Font.frauncesMediumItalic(11.5))
                    .foregroundStyle(textSecondary)
            }

            Text("ENLIGHTEND.APP")
                .font(LibraryPalette.Font.interSemiBold(9.5))
                .tracking(1.5)
                .foregroundStyle(LibraryPalette.accent.opacity(0.8))
                .padding(.top, 8)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(bg)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(border, lineWidth: 2)
                .padding(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(LibraryPalette.accent.opacity(0.4), lineWidth: 1)
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    @MainActor
    private func shareCardImage() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        let renderer = ImageRenderer(content: cardView.frame(width: 380))
        renderer.scale = UIScreen.main.scale

        guard let image = renderer.uiImage else { return }

        let av = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first?.rootViewController {
            root.present(av, animated: true)
        }
    }
}
