import Foundation
import AVFoundation
import MediaPlayer
import UIKit

enum PlaybackState: Equatable {
    case idle
    case playing
    case paused
}

enum ListeningSpeed: String, CaseIterable, Identifiable {
    case unhurried = "0.85x"
    case natural = "1.0x"
    case brisk = "1.15x"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .unhurried: return "Unhurried"
        case .natural: return "Natural"
        case .brisk: return "Brisk"
        }
    }

    var rateMultiplier: Float {
        switch self {
        case .unhurried: return 0.88
        case .natural: return 1.0
        case .brisk: return 1.15
        }
    }
}

enum AmbientDroneMode: String, CaseIterable, Identifiable {
    case off = "Off"
    case gentle = "Gentle"
    case immersive = "Immersive"

    var id: String { rawValue }

    var volume: Float {
        switch self {
        case .off: return 0.0
        case .gentle: return 0.22
        case .immersive: return 0.42
        }
    }
}

// Master store for the native sacred audio recitation and acoustic tanpura reader.
// Coordinates AVSpeechSynthesizer, acoustic drone synthesis, lock-screen
// Now Playing metadata, and synchronized paragraph highlighting.
@MainActor
final class AudioReaderStore: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = AudioReaderStore()

    @Published private(set) var state: PlaybackState = .idle
    @Published private(set) var currentParagraphIndex: Int = 0
    @Published private(set) var paragraphs: [String] = []
    @Published private(set) var currentChapterId: String?
    @Published private(set) var currentChapterTitle: String = ""
    @Published private(set) var currentStoryTitle: String = ""
    @Published private(set) var currentEpic: String = ""

    @Published var speed: ListeningSpeed = .natural {
        didSet {
            if state == .playing {
                speakCurrentParagraph()
            }
        }
    }

    @Published var ambientMode: AmbientDroneMode = .gentle {
        didSet {
            updateAmbientPlayback()
        }
    }

    @Published var isSheetPresented: Bool = false

    private let synthesizer = AVSpeechSynthesizer()
    private var isConfigured = false
    private let tanpura = TanpuraSynthesizer.shared

    override private init() {
        super.init()
        synthesizer.delegate = self
        setupAudioSession()
        setupRemoteCommands()
    }

    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers, .defaultToSpeaker])
            try session.setActive(true)
        } catch {
            print("Failed to activate AVAudioSession:", error)
        }
    }

    private func setupRemoteCommands() {
        let commandCenter = MPRemoteCommandCenter.shared()

        commandCenter.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.play() }
            return .success
        }
        commandCenter.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.pause() }
            return .success
        }
        commandCenter.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.togglePlayPause() }
            return .success
        }
        commandCenter.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.skipForward() }
            return .success
        }
        commandCenter.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.skipBackward() }
            return .success
        }
    }

    func loadChapter(_ chapter: Chapter, autoPlay: Bool = false) {
        if currentChapterId == chapter.id && !paragraphs.isEmpty {
            if autoPlay && state != .playing {
                play()
            }
            return
        }

        stop()
        currentChapterId = chapter.id
        currentChapterTitle = chapter.title
        currentStoryTitle = chapter.story.title
        currentEpic = chapter.story.epic

        var pieces: [String] = []
        // Opening title
        pieces.append("Chapter \(chapter.sequence): \(chapter.title).")

        // Recap if present
        if let recap = chapter.recap, !recap.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            pieces.append("Previously: \(recap)")
        }

        // Narrative paragraphs
        let bodyParagraphs = chapter.body
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        pieces.append(contentsOf: bodyParagraphs)

        // Significance
        let sig = chapter.significance.trimmingCharacters(in: .whitespacesAndNewlines)
        if !sig.isEmpty {
            pieces.append("Significance: \(sig)")
        }

        paragraphs = pieces
        currentParagraphIndex = 0

        updateNowPlaying()

        if autoPlay {
            play()
        }
    }

    func play() {
        guard !paragraphs.isEmpty else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        state = .playing
        speakCurrentParagraph()
        updateAmbientPlayback()
        updateNowPlaying()
    }

    func pause() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if synthesizer.isSpeaking {
            synthesizer.pauseSpeaking(at: .immediate)
        }
        state = .paused
        tanpura.pause()
        updateNowPlaying()
    }

    func togglePlayPause() {
        if state == .playing {
            pause()
        } else {
            play()
        }
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        tanpura.stop()
        state = .idle
        currentParagraphIndex = 0
        updateNowPlaying()
    }

    func skipForward() {
        guard currentParagraphIndex < paragraphs.count - 1 else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        currentParagraphIndex += 1
        if state == .playing {
            speakCurrentParagraph()
        } else {
            updateNowPlaying()
        }
    }

    func skipBackward() {
        guard currentParagraphIndex > 0 else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        currentParagraphIndex -= 1
        if state == .playing {
            speakCurrentParagraph()
        } else {
            updateNowPlaying()
        }
    }

    func seekToParagraph(index: Int) {
        guard index >= 0 && index < paragraphs.count else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        currentParagraphIndex = index
        if state == .playing {
            speakCurrentParagraph()
        } else {
            updateNowPlaying()
        }
    }

    private func speakCurrentParagraph() {
        guard currentParagraphIndex < paragraphs.count else {
            stop()
            return
        }

        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let rawText = paragraphs[currentParagraphIndex]
        let utterance = AVSpeechUtterance(string: rawText)

        // Prioritize English (India) voice for respectful itihasic name pronunciation
        if let inVoice = AVSpeechSynthesisVoice(language: "en-IN") {
            utterance.voice = inVoice
        } else {
            utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        }

        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * speed.rateMultiplier
        utterance.pitchMultiplier = 0.95 // Grounded, warm tone
        utterance.preUtteranceDelay = 0.15
        utterance.postUtteranceDelay = 0.35

        synthesizer.speak(utterance)
        updateNowPlaying()
    }

    private func updateAmbientPlayback() {
        if state == .playing && ambientMode != .off {
            tanpura.start(volume: ambientMode.volume)
        } else {
            tanpura.pause()
        }
    }

    private func updateNowPlaying() {
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: currentChapterTitle.isEmpty ? "Sacred Story" : currentChapterTitle,
            MPMediaItemPropertyArtist: currentStoryTitle.isEmpty ? "enlightend" : "\(currentStoryTitle) · \(currentEpic)",
            MPMediaItemPropertyAlbumTitle: "enlightend",
            MPNowPlayingInfoPropertyPlaybackRate: state == .playing ? 1.0 : 0.0,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: Double(currentParagraphIndex * 15),
            MPMediaItemPropertyPlaybackDuration: Double(max(1, paragraphs.count) * 15)
        ]

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    // MARK: - AVSpeechSynthesizerDelegate

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            guard self.state == .playing else { return }
            if self.currentParagraphIndex < self.paragraphs.count - 1 {
                self.currentParagraphIndex += 1
                self.speakCurrentParagraph()
            } else {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                self.stop()
            }
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        // Intentionally no-op on cancel to allow seekToParagraph
    }
}
