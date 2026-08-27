import SwiftUI
import AVFoundation
import UIKit

public struct SacredShlokaCardView: View {
    public let shloka: SacredShloka

    @State private var isPlaying = false
    @State private var showPadaChedha = false
    @State private var showShareSheet = false
    @State private var speechSynthesizer = AVSpeechSynthesizer()

    public init(shloka: SacredShloka) {
        self.shloka = shloka
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header: Diya badge + Chanting button
            HStack(alignment: .center) {
                HStack(spacing: 6) {
                    DiyaFlame()
                        .fill(LibraryPalette.accent)
                        .frame(width: 11, height: 11)
                    Text("SACRED SHLOKA")
                        .font(LibraryPalette.Font.interSemiBold(10.5))
                        .tracking(1.0)
                        .foregroundStyle(LibraryPalette.accent)
                    Text("· \(shloka.source)")
                        .font(LibraryPalette.Font.interRegular(10.5))
                        .foregroundStyle(LibraryPalette.textMuted)
                }

                Spacer()

                HStack(spacing: 8) {
                    Button {
                        showShareSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 11))
                            .foregroundStyle(LibraryPalette.accent)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 6)
                            .background(LibraryPalette.bgCardRaised)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Share sacred verse card")

                    Button {
                        toggleChant()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: isPlaying ? "stop.fill" : "play.fill")
                                .font(.system(size: 9))
                            Text(isPlaying ? "Chanting…" : "Listen")
                                .font(LibraryPalette.Font.interSemiBold(11))
                        }
                        .foregroundStyle(isPlaying ? LibraryPalette.accentTextOn : LibraryPalette.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(isPlaying ? LibraryPalette.accent : LibraryPalette.accent.opacity(0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(LibraryPalette.accent.opacity(0.4), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }

            Text(shloka.title)
                .font(LibraryPalette.Font.frauncesSemiBold(17))
                .foregroundStyle(LibraryPalette.textPrimary)

            // Devanagari Script
            Text(shloka.devanagari)
                .font(.system(size: 17, weight: .medium, design: .serif))
                .lineSpacing(6)
                .foregroundStyle(LibraryPalette.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(LibraryPalette.bgCardRaised)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))

            // IAST
            Text(shloka.iast)
                .font(LibraryPalette.Font.frauncesMediumItalic(13))
                .lineSpacing(5)
                .foregroundStyle(LibraryPalette.accent)

            // English Translation
            Text("\"\(shloka.translation)\"")
                .font(LibraryPalette.Font.interRegular(13.5))
                .lineSpacing(5)
                .foregroundStyle(LibraryPalette.textSecondary)

            // Pada-Chedha Breakdown Accordion
            VStack(alignment: .leading, spacing: 8) {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showPadaChedha.toggle()
                    }
                } label: {
                    HStack {
                        Text("Word-by-Word Breakdown (Pada-Chedha)")
                            .font(LibraryPalette.Font.interSemiBold(11.5))
                            .foregroundStyle(LibraryPalette.textMuted)
                        Spacer()
                        Image(systemName: showPadaChedha ? "chevron.up" : "chevron.down")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(LibraryPalette.textMuted)
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)

                if showPadaChedha {
                    FlowLayout(spacing: 8) {
                        ForEach(shloka.padaChedha) { pada in
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 4) {
                                    Text(pada.sanskrit)
                                        .font(.system(size: 11.5, weight: .medium, design: .serif))
                                        .foregroundStyle(LibraryPalette.accent)
                                    Text("(\(pada.word))")
                                        .font(LibraryPalette.Font.interRegular(10))
                                        .foregroundStyle(LibraryPalette.textMuted)
                                }
                                Text(pada.meaning)
                                    .font(LibraryPalette.Font.interRegular(11))
                                    .foregroundStyle(LibraryPalette.textPrimary)
                            }
                            .padding(.horizontal, 9)
                            .padding(.vertical, 6)
                            .background(LibraryPalette.bgCardRaised)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(LibraryPalette.hairline, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
        .padding(16)
        .background(LibraryPalette.bgCard)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(LibraryPalette.hairlineStrong, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .sheet(isPresented: $showShareSheet) {
            ShareContemplationSheet(
                data: ContemplationCardData(
                    title: shloka.title,
                    source: shloka.source,
                    devanagari: shloka.devanagari,
                    iast: shloka.iast,
                    quote: shloka.translation
                )
            )
            .presentationDetents([.fraction(0.85), .large])
            .presentationDragIndicator(.visible)
        }
        .onDisappear {
            stopChant()
        }
    }

    private func toggleChant() {
        if isPlaying {
            stopChant()
        } else {
            startChant()
        }
    }

    private func startChant() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        TanpuraSynthesizer.shared.start(volume: 0.16)

        let utterance = AVSpeechUtterance(string: shloka.chantText)
        let voice = AVSpeechSynthesisVoice(language: "hi-IN")
            ?? AVSpeechSynthesisVoice(language: "en-IN")
            ?? AVSpeechSynthesisVoice(language: "en-US")
        utterance.voice = voice
        utterance.rate = 0.38 // Meditative, steady cadence
        utterance.pitchMultiplier = 0.88

        speechSynthesizer.stopSpeaking(at: .immediate)
        speechSynthesizer.speak(utterance)
        isPlaying = true

        // Schedule stop when speech ends (estimated from text length at slow rate)
        let estimatedSeconds = Double(shloka.chantText.count) * 0.11
        DispatchQueue.main.asyncAfter(deadline: .now() + estimatedSeconds) {
            if isPlaying {
                stopChant()
            }
        }
    }

    private func stopChant() {
        speechSynthesizer.stopSpeaking(at: .immediate)
        TanpuraSynthesizer.shared.stop()
        isPlaying = false
    }
}
