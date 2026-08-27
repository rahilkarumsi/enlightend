import SwiftUI

// An illuminated drawer presenting the sacred audio recitation and
// meditative acoustic tanpura drone. Strictly follows DESIGN.md:
// zero drop-shadows, tone steps + 1px hairline borders, Fraunces serif
// and Inter typography, with tactile spring haptics.
struct AudioCompanionSheet: View {
    @ObservedObject var store = AudioReaderStore.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            VStack(spacing: 0) {
                topHeader
                ScrollView {
                    VStack(spacing: 24) {
                        heroCard
                        paragraphPreviewCard
                        controlsSection
                        settingsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 36)
                }
            }
        }
    }

    private var topHeader: some View {
        HStack {
            Text("AUDIO COMPANION")
                .font(LibraryPalette.Font.interSemiBold(11))
                .tracking(1.0)
                .foregroundStyle(LibraryPalette.accent)

            Spacer()

            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(LibraryPalette.textSecondary)
                    .frame(width: 28, height: 28)
                    .background(LibraryPalette.bgCardRaised)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 8)
    }

    private var heroCard: some View {
        VStack(spacing: 8) {
            Text(store.currentEpic.uppercased())
                .font(LibraryPalette.Font.interSemiBold(11))
                .tracking(0.8)
                .foregroundStyle(LibraryPalette.accent)

            Text(store.currentChapterTitle)
                .font(LibraryPalette.Font.frauncesMedium(22))
                .foregroundStyle(LibraryPalette.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text(store.currentStoryTitle)
                .font(LibraryPalette.Font.frauncesMediumItalic(14))
                .foregroundStyle(LibraryPalette.textSecondary)

            // Equalizer pulse
            EqualizerBarsView(isPlaying: store.state == .playing)
                .frame(height: 20)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .background(LibraryPalette.bgCard)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var paragraphPreviewCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("PARAGRAPH \(store.currentParagraphIndex + 1) OF \(max(1, store.paragraphs.count))")
                    .font(LibraryPalette.Font.interSemiBold(10))
                    .tracking(0.6)
                    .foregroundStyle(LibraryPalette.textMuted)

                Spacer()

                Text(store.state == .playing ? "Reciting" : (store.state == .paused ? "Paused" : "Ready"))
                    .font(LibraryPalette.Font.interRegular(10.5))
                    .foregroundStyle(store.state == .playing ? LibraryPalette.accent : LibraryPalette.textMuted)
            }

            let text = store.currentParagraphIndex < store.paragraphs.count
                ? store.paragraphs[store.currentParagraphIndex]
                : ""

            Text(text)
                .font(LibraryPalette.Font.interRegular(13.5))
                .foregroundStyle(LibraryPalette.textPrimary)
                .lineLimit(4)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LibraryPalette.bgCardRaised)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairline, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var controlsSection: some View {
        HStack(spacing: 28) {
            Button { store.skipBackward() } label: {
                Image(systemName: "backward.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(store.currentParagraphIndex > 0 ? LibraryPalette.textPrimary : LibraryPalette.textMuted.opacity(0.4))
            }
            .disabled(store.currentParagraphIndex == 0)

            Button { store.togglePlayPause() } label: {
                ZStack {
                    Circle()
                        .fill(LibraryPalette.accent)
                        .frame(width: 60, height: 60)

                    Image(systemName: store.state == .playing ? "pause.fill" : "play.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(LibraryPalette.accentTextOn)
                        .offset(x: store.state == .playing ? 0 : 1.5)
                }
            }
            .buttonStyle(.plain)

            Button { store.skipForward() } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(store.currentParagraphIndex < store.paragraphs.count - 1 ? LibraryPalette.textPrimary : LibraryPalette.textMuted.opacity(0.4))
            }
            .disabled(store.currentParagraphIndex >= store.paragraphs.count - 1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private var settingsSection: some View {
        VStack(spacing: 16) {
            // Speed picker
            VStack(alignment: .leading, spacing: 8) {
                Text("CADENCE")
                    .font(LibraryPalette.Font.interSemiBold(10))
                    .tracking(0.8)
                    .foregroundStyle(LibraryPalette.textMuted)

                HStack(spacing: 8) {
                    ForEach(ListeningSpeed.allCases) { speed in
                        let isSelected = store.speed == speed
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            store.speed = speed
                        } label: {
                            Text("\(speed.label) (\(speed.rawValue))")
                                .font(LibraryPalette.Font.interRegular(12.5))
                                .foregroundStyle(isSelected ? LibraryPalette.accent : LibraryPalette.textSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(isSelected ? LibraryPalette.accent.opacity(0.12) : LibraryPalette.bgCard)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(isSelected ? LibraryPalette.accent : LibraryPalette.hairline, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Ambient Tanpura picker
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("SACRED AMBIANCE")
                        .font(LibraryPalette.Font.interSemiBold(10))
                        .tracking(0.8)
                        .foregroundStyle(LibraryPalette.textMuted)
                    Spacer()
                    Text("Tanpura Drone")
                        .font(LibraryPalette.Font.frauncesMediumItalic(11.5))
                        .foregroundStyle(LibraryPalette.accent)
                }

                HStack(spacing: 8) {
                    ForEach(AmbientDroneMode.allCases) { mode in
                        let isSelected = store.ambientMode == mode
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            store.ambientMode = mode
                        } label: {
                            Text(mode.rawValue)
                                .font(LibraryPalette.Font.interRegular(12.5))
                                .foregroundStyle(isSelected ? LibraryPalette.accent : LibraryPalette.textSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(isSelected ? LibraryPalette.accent.opacity(0.12) : LibraryPalette.bgCard)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(isSelected ? LibraryPalette.accent : LibraryPalette.hairline, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(16)
        .background(LibraryPalette.bgCard)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(LibraryPalette.hairline, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// 4-bar delicate equalizer animation with organic spring delays
private struct EqualizerBarsView: View {
    let isPlaying: Bool
    @State private var phase = false

    var body: some View {
        HStack(alignment: .center, spacing: 4) {
            bar(height: isPlaying ? (phase ? 16 : 6) : 4, delay: 0.0)
            bar(height: isPlaying ? (phase ? 8 : 18) : 6, delay: 0.2)
            bar(height: isPlaying ? (phase ? 19 : 7) : 8, delay: 0.1)
            bar(height: isPlaying ? (phase ? 6 : 15) : 5, delay: 0.3)
        }
        .onAppear {
            if isPlaying {
                withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
                    phase = true
                }
            }
        }
        .onChange(of: isPlaying) { _, playing in
            if playing {
                withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
                    phase = true
                }
            } else {
                withAnimation(.easeOut(duration: 0.2)) {
                    phase = false
                }
            }
        }
    }

    private func bar(height: CGFloat, delay: Double) -> some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(isPlaying ? LibraryPalette.accent : LibraryPalette.textMuted.opacity(0.4))
            .frame(width: 3, height: height)
    }
}
