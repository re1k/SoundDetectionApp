//
//  SoundDetector.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  Mic windows -> model -> decision rules -> onAlert(alertKey).
//  alertKey is a SoundAlert.key: adhan, iqama, metro, doorbell, danger, microwave, email.
//

import Foundation

nonisolated final class SoundDetector: @unchecked Sendable {

    /// Model output name -> SoundAlert.key ("call" is split into adhan / iqama by prayer time).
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
    /// Test mode: adhan/iqama at any time and metro doors without riding (for demos / testing).
    var isTestMode: @Sendable () -> Bool = { false }
    /// Test mode only: when the last "adhan" alert fired, so a call 10-30 min later counts as iqama.
    private var testAdhanAt: Date?

    private let capture: AudioCaptureManager
    private let runner: SoundModelRunner
    private let engine: DecisionEngine
    private let prayer = PrayerTimes()
    private let transit = TransitDetector()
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
    }

    func start() throws {
        Task { await prayer.refreshIfNeeded() }
        transit.start()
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
        transit.stop()
    }

    private func handle(_ window: [Float]) {
        let start = Date()
        guard let out = try? runner.predict(window) else { return }
        print("predict ms:", Date().timeIntervalSince(start) * 1000)
        
        let y = out.yamnet
        if y.count == 521 {
            // Speech or shouting opens the door for Voho
            if [0, 1, 2, 6, 9].contains(where: { y[$0] > 0.2 }) {
                NameSpotter.shared.speechDetected()
            }
            // YAMNet's own doorbell classes, as a backup
            if max(y[349], y[350]) > 0.3, isEnabled("doorbell"),
               Date().timeIntervalSince(lastDoorbellAt) > 60 {
                lastDoorbellAt = .now
                DispatchQueue.main.async { self.onAlert?("doorbell") }
            }
            // For tuning
            print("custom \(out.custom) | alarm \([382, 390, 391, 393, 394].map { y[$0] }.max()!) | bell \(max(y[349], y[350]))")
        }
        let testMode = isTestMode()
        let phase = testMode ? testPhase() : prayer.phase()
        let inVehicle = testMode ? false : transit.inVehicle
        // door alerts stay on for a while after "automotive" was last seen: underground the phone
        // often reports "stationary" / "unknown" between stations, and you walk when you change lines
        let onMetro = testMode || transit.recentlyInVehicle

        let alerts = engine.step(out, enabled: { [self] sound in
            switch sound {
            case "call":
                // adhan / iqama only near prayer time and never on the metro (train noise sounds like the adhan)
                guard let phase, !inVehicle else { return false }
                return isEnabled(phase == .adhan ? "adhan" : "iqama")
            case "metro_door":
                return onMetro && isEnabled("metro")
            default:
                guard let key = Self.keyForModelSound[sound] else { return false }
                return isEnabled(key)
            }
        })

        for alert in alerts {
            let key = alert.sound == "call" ? (phase == .iqama ? "iqama" : "adhan")
                                            : (Self.keyForModelSound[alert.sound] ?? alert.sound)
            
            if key == "doorbell" {
                if Date().timeIntervalSince(lastDoorbellAt) < 60 { continue }
                lastDoorbellAt = .now
            }
            if testMode && key == "adhan" { testAdhanAt = .now }
            DispatchQueue.main.async { self.onAlert?(key) }
        }
    }

    /// Test mode stand-in for prayer times: a call is the adhan, unless it comes 10-30 min after the last one.
    private func testPhase(now: Date = .now) -> PrayerTimes.Phase {
        guard let last = testAdhanAt else { return .adhan }
        let minutes = now.timeIntervalSince(last) / 60
        return (10...30).contains(minutes) ? .iqama : .adhan
    }
}
