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
        guard waits.indices.contains(index) else { return }

        var time = 0.0
        let events = waits[index].map { wait in
            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: parameters(strength),
                relativeTime: time,
                duration: 0.15)
            time += Double(wait) / 1000
            return event
        }
        start(events)
    }

    /// نبضة قصيرة وحدة بنفس القوة، للإحساس بالتغيير وقت سحب السلايدر
    static func tick(strength: Double) {
        let event = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: parameters(strength),
            relativeTime: 0)
        start([event])
    }

    // Same mapping as the watch: never fully silent, so 0 still feels a little
    private static func parameters(_ strength: Double) -> [CHHapticEventParameter] {
        [
            CHHapticEventParameter(parameterID: .hapticIntensity,
                                   value: Float(0.3 + 0.7 * strength)),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
        ]
    }

    private static func start(_ events: [CHHapticEvent]) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }

        // iOS mutes haptics while the mic is recording unless we allow them
        try? AVAudioSession.sharedInstance().setAllowHapticsAndSystemSoundsDuringRecording(true)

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
