//
//  SoundDetector.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  Mic windows -> model -> decision rules -> onAlert(alertKey).
//  alertKey is a SoundAlert.key: adhan, iqama, metro, doorbell, danger, microwave, email.
//

import Foundation

nonisolated final class SoundDetector: @unchecked Sendable {

    /// Model output name -> SoundAlert.key ("call" is split into adhan / iqama, see callPhase).
    static let keyForModelSound: [String: String] = [
        "metro_door": "metro",
        "doorbell": "doorbell",
        "microwave": "microwave",
        "alarm": "danger",
        "email": "email",
    ]

    /// Called on the main queue when a sound should be announced.
    var onAlert: (@Sendable (String) -> Void)?
    /// Is this SoundAlert.key switched on? Called on the inference queue.
    var isEnabled: @Sendable (String) -> Bool = { _ in true }
    /// When the current adhan started: a call 10-20 min later is the iqama.
    private var lastAdhanHeardAt: Date?
    private let iqamaWindow: ClosedRange<Double>
    /// Minutes around each prayer time where the adhan rule relaxes (v5), nil for older configs.
    private let prayerWindow: ClosedRange<Double>?

    private let capture: AudioCaptureManager
    private let runner: SoundModelRunner
    private let engine: DecisionEngine
    private let fingerprints: FingerprintMatcher?
    private let alarmIndex: Int?
    private var lastDoorbellAt = Date.distantPast
    private let inference = DispatchQueue(label: "sound.inference")
    private static let maxPending = 8   // ~2 s of audio waiting at most (0.25 s hop)
    private let pendingLock = NSLock()
    private var pending = 0

    init() throws {
        runner = try SoundModelRunner()
        let config = try ModelConfig.load()
        engine = DecisionEngine(config: config)
        capture = AudioCaptureManager(hopSize: config.input.hop_samples)
        let minutes = config.custom_rules["call"]?.iqama_after_minutes ?? [10, 20]
        iqamaWindow = minutes[0]...minutes[1]
        prayerWindow = config.custom_rules["call"]?.prayer_time.map { $0.window_minutes[0]...$0.window_minutes[1] }
        fingerprints = try? FingerprintMatcher()   // email; detection still runs without it
        alarmIndex = config.outputs.custom_scores.firstIndex(of: "alarm")
    }

    func start() throws {
        fingerprints?.onMatch = { [weak self] sound, score in
            guard let self, self.isEnabled(sound) else { return }
            print("fingerprint \(sound) \(score)")
            DispatchQueue.main.async { self.onAlert?(sound) }
        }
        let fp = fingerprints
        capture.onSamples = { samples in fp?.feed(samples) }
        capture.onWindow = { [weak self] window in
            guard let self else { return }
            // If the model falls behind, drop windows instead of building a growing delay
            let skip = pendingLock.withLock {
                if self.pending >= Self.maxPending { return true }
                self.pending += 1
                return false
            }
            if skip { return }
            inference.async { [weak self] in
                guard let self else { return }
                handle(window)
                pendingLock.withLock { self.pending -= 1 }
            }
        }
        try capture.start()
    }

    func stop() {
        capture.stop()
    }

    private func handle(_ window: [Float]) {
        let start = Date()
        guard let out = try? runner.predict(window) else { return }
        print("predict ms:", Date().timeIntervalSince(start) * 1000)
        
        let y = out.yamnet
        let nearPrayer = prayerWindow.map { PrayerClock.shared.isNearPrayer(window: $0) } ?? false
        if y.count == 521 {
            // Speech or shouting opens the door for Voho
            if [0, 1, 2, 6, 9].contains(where: { y[$0] > 0.2 }) {
                NameSpotter.shared.speechDetected()
            }
            // YAMNet's own doorbell classes, as a backup. Not while the model hears an alarm: the Saudi
            // alert beeps reach bell > 0.3 in 14% of noisy alarm clips (7% with this check), never microwave.
            let alarmNow = alarmIndex.map { $0 < out.custom.count ? out.custom[$0] : 0 } ?? 0
            if max(y[349], y[350]) > 0.3, alarmNow < 0.5, isEnabled("doorbell"),
               Date().timeIntervalSince(lastDoorbellAt) > 60 {
                lastDoorbellAt = .now
                DispatchQueue.main.async { self.onAlert?("doorbell") }
            }
            // For tuning
            print("custom \(out.custom) | prayer \(nearPrayer) | alarm \([382, 390, 391, 393, 394].map { y[$0] }.max()!) | bell \(max(y[349], y[350]))")
        }
        // v5 (user 2026-12-31): the adhan works all day at 0.95; near an Umm al-Qura prayer time
        // (computed on the phone) it relaxes to 0.8. No motion condition.
        // Adhan vs iqama: a call 10-20 min after the adhan started is the iqama.
        let phase = callPhase()

        let alerts = engine.step(out, nearPrayer: nearPrayer, enabled: { [self] sound in
            switch sound {
            case "call":
                // start of an adhan (none in the last 30 min): the iqama is 10-30 min after this
                if phase == "adhan", Date.now.timeIntervalSince(lastAdhanHeardAt ?? .distantPast) > iqamaWindow.upperBound * 60 {
                    lastAdhanHeardAt = .now      // even if the adhan card is off
                }
                return isEnabled(phase)
            default:
                guard let key = Self.keyForModelSound[sound] else { return false }
                return isEnabled(key)
            }
        })

        for alert in alerts {
            let key = alert.sound == "call" ? phase : (Self.keyForModelSound[alert.sound] ?? alert.sound)
            if key == "doorbell" {
                if Date().timeIntervalSince(lastDoorbellAt) < 60 { continue }
                lastDoorbellAt = .now
            }
            DispatchQueue.main.async { self.onAlert?(key) }
        }
    }

    /// "iqama" if an adhan started 10-20 min ago, otherwise "adhan".
    private func callPhase(now: Date = .now) -> String {
        guard let last = lastAdhanHeardAt else { return "adhan" }
        return iqamaWindow.contains(now.timeIntervalSince(last) / 60) ? "iqama" : "adhan"
    }
}
