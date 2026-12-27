// Target: iPhone only
import AVFAudio
import CoreHaptics

// Previews a vibration on the phone with the same rhythm the watch plays
@MainActor
enum PatternHaptics {
    private static var engine: CHHapticEngine?

    // Keep in step with Haptics.patterns on the watch (milliseconds after each tap)
    private static let waits: [[Int]] = [
        [1400],
        [600, 1400],
        [600, 600, 1400],
        [1400, 1400],
        [600, 1400, 1400],
        [1400, 600, 1400]
    ]

    static func play(_ index: Int, strength: Double) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              waits.indices.contains(index) else { return }

        // iOS mutes haptics while the mic is recording unless we allow them
        try? AVAudioSession.sharedInstance().setAllowHapticsAndSystemSoundsDuringRecording(true)

        var time = 0.0
        let events = waits[index].map { wait in
            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity,
                                           value: Float(0.3 + 0.7 * strength)),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
                ],
                relativeTime: time,
                duration: 0.15)
            time += Double(wait) / 1000
            return event
        }

        do {
            if engine == nil { engine = try CHHapticEngine() }
            try engine?.start()
            let pattern = try CHHapticPattern(events: events, parameters: [])
            try engine?.makePlayer(with: pattern).start(atTime: CHHapticTimeImmediate)
        } catch {
            engine = nil   // make a fresh one on the next tap
        }
    }
}
