import SwiftUI
import UIKit
import AVFoundation

public struct DharmicGlossSheet: View {
    public let entry: GlossaryEntry
    @Environment(\.dismiss) private var dismiss
    private static let speechSynthesizer = AVSpeechSynthesizer()

    public init(entry: GlossaryEntry) {
        self.entry = entry
    }

    public var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // Header
                HStack(alignment: .center) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(categoryColor)
                            .frame(width: 6, height: 6)
                        Text(entry.category.uppercased())
                            .font(LibraryPalette.Font.interSemiBold(11))
                            .tracking(1.0)
                            .foregroundStyle(categoryColor)
                    }

                    Spacer()

                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        dismiss()
                    } label: {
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
                .padding(.bottom, 12)

                // Term, Sanskrit & Audio Pronunciation
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(entry.term)
                        .font(LibraryPalette.Font.frauncesMedium(28))
                        .foregroundStyle(LibraryPalette.textPrimary)

                    Text(entry.sanskrit)
                        .font(LibraryPalette.Font.frauncesRegular(20))
                        .foregroundStyle(LibraryPalette.accent)

                    Spacer()

                    Button {
                        speakPronunciation()
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(LibraryPalette.accent)
                            .frame(width: 32, height: 32)
                            .background(LibraryPalette.bgCardRaised)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Listen to pronunciation")
                }
                .padding(.bottom, 14)

                // Definition
                Text(entry.definition)
                    .font(LibraryPalette.Font.interRegular(15))
                    .lineSpacing(5)
                    .foregroundStyle(LibraryPalette.textPrimary)
                    .padding(.bottom, 20)

                // Dharmic Significance Block
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(LibraryPalette.accent)
                        Text("DHARMIC SIGNIFICANCE")
                            .font(LibraryPalette.Font.interSemiBold(11))
                            .tracking(0.8)
                            .foregroundStyle(LibraryPalette.accent)
                    }

                    Text(entry.dharmicSignificance)
                        .font(LibraryPalette.Font.frauncesMediumItalic(14))
                        .lineSpacing(5)
                        .foregroundStyle(LibraryPalette.textSecondary)
                }
                .padding(14)
                .background(LibraryPalette.bgCardRaised)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(LibraryPalette.hairline, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Spacer()
            }
            .padding(24)
        }
    }

    private func speakPronunciation() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if Self.speechSynthesizer.isSpeaking {
            Self.speechSynthesizer.stopSpeaking(at: .immediate)
        }
        let toSpeak = entry.sanskrit.isEmpty ? entry.term : entry.sanskrit
        let utterance = AVSpeechUtterance(string: toSpeak)
        utterance.voice = AVSpeechSynthesisVoice(language: "hi-IN") ?? AVSpeechSynthesisVoice(language: "en-IN")
        utterance.rate = 0.42
        utterance.pitchMultiplier = 1.0
        Self.speechSynthesizer.speak(utterance)
    }

    private var categoryColor: Color {
        switch entry.category.lowercased() {
        case "philosophy":
            return LibraryPalette.accent
        case "weapon":
            return LibraryPalette.accent
        case "ritual":
            return LibraryPalette.accent
        case "tradition":
            return LibraryPalette.accent
        default:
            return LibraryPalette.accent
        }
    }
}
