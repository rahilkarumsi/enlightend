import Foundation
import AVFoundation

// Mathematical acoustic synthesis of a traditional 4-string Indian tanpura drone.
// Sourced from classical acoustics (fundamental Sa at 138.59 Hz / C#3,
// Pa at 207.65 Hz, and high Sa at 277.18 Hz) with jawari harmonic bridge
// overtones. Synthesizes a seamless 4-second stereo PCM buffer in memory on demand,
// requiring zero external audio assets or downloads.
final class TanpuraSynthesizer: @unchecked Sendable {
    static let shared = TanpuraSynthesizer()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var buffer: AVAudioPCMBuffer?
    private var isEngineRunning = false

    private init() {
        setupEngine()
        buffer = generateTanpuraBuffer()
    }

    private func setupEngine() {
        engine.attach(player)
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!
        engine.connect(player, to: engine.mainMixerNode, format: format)
    }

    func setVolume(_ volume: Float) {
        player.volume = max(0.0, min(1.0, volume))
    }

    func start(volume: Float = 0.25) {
        guard let buffer = buffer else { return }
        setVolume(volume)

        do {
            if !isEngineRunning {
                try engine.start()
                isEngineRunning = true
            }
            if !player.isPlaying {
                player.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
                player.play()
            }
        } catch {
            print("Could not start Tanpura engine:", error)
        }
    }

    func pause() {
        if player.isPlaying {
            player.pause()
        }
    }

    func stop() {
        if player.isPlaying {
            player.stop()
        }
        if isEngineRunning {
            engine.stop()
            isEngineRunning = false
        }
    }

    // Generates a 4-second rhythmic tanpura cycle:
    // String 1 (Pa, 207.65 Hz) at t = 0.0s
    // String 2 (High Sa, 277.18 Hz) at t = 1.0s
    // String 3 (High Sa, 277.18 Hz) at t = 2.0s
    // String 4 (Kharaj Sa, 138.59 Hz) at t = 3.0s
    private func generateTanpuraBuffer() -> AVAudioPCMBuffer? {
        let sampleRate: Double = 44100.0
        let duration: Double = 4.0
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2),
              let pcm = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        pcm.frameLength = frameCount

        guard let leftChannel = pcm.floatChannelData?[0],
              let rightChannel = pcm.floatChannelData?[1] else {
            return nil
        }

        // Clear buffer
        for i in 0..<Int(frameCount) {
            leftChannel[i] = 0.0
            rightChannel[i] = 0.0
        }

        struct TanpuraString {
            let startSec: Double
            let fundamental: Double
            let pan: Float // -1 left to +1 right
        }

        let strings: [TanpuraString] = [
            TanpuraString(startSec: 0.0, fundamental: 207.65, pan: -0.3), // Pa
            TanpuraString(startSec: 1.0, fundamental: 277.18, pan: 0.2),  // Sa
            TanpuraString(startSec: 2.0, fundamental: 277.18, pan: -0.1), // Sa
            TanpuraString(startSec: 3.0, fundamental: 138.59, pan: 0.1)   // Kharaj Sa
        ]

        // Harmonics with classical jawari bridge shimmer
        let harmonics: [(multiplier: Double, weight: Double)] = [
            (1.0, 0.45),
            (2.0, 0.28),
            (3.0, 0.18),
            (4.0, 0.12),
            (5.0, 0.07),
            (6.0, 0.04)
        ]

        for s in strings {
            let startFrame = Int(s.startSec * sampleRate)
            // String rings across the 4s duration and wraps around smoothly
            for frame in 0..<Int(frameCount) {
                let dtFrames = (frame >= startFrame) ? (frame - startFrame) : (Int(frameCount) - startFrame + frame)
                let t = Double(dtFrames) / sampleRate

                // Warm exponential string decay
                let envelope = exp(-t / 1.75) * (1.0 - exp(-t * 80.0)) // soft attack + ringing decay
                guard envelope > 0.001 else { continue }

                var sample: Double = 0.0
                for h in harmonics {
                    let freq = s.fundamental * h.multiplier
                    // Jawari micro-shimmer modulation
                    let phase = 2.0 * Double.pi * freq * t + 0.06 * sin(2.0 * Double.pi * 3.5 * t)
                    sample += sin(phase) * h.weight
                }

                let finalSample = Float(sample * envelope * 0.22)
                let leftGain = (1.0 - s.pan) * 0.5
                let rightGain = (1.0 + s.pan) * 0.5

                leftChannel[frame] += finalSample * leftGain
                rightChannel[frame] += finalSample * rightGain
            }
        }

        // Apply gentle master limiting to prevent clipping
        for i in 0..<Int(frameCount) {
            leftChannel[i] = max(-0.95, min(0.95, leftChannel[i]))
            rightChannel[i] = max(-0.95, min(0.95, rightChannel[i]))
        }

        return pcm
    }
}
