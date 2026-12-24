//
//  SoundDetector.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  Mic windows -> model -> decision rules -> onAlert(alertKey).
//  alertKey is a SoundAlert.key: adhan, iqama, metro, doorbell, danger, microwave.
//

import Foundation

nonisolated final class SoundDetector: @unchecked Sendable {

    /// Model output name -> SoundAlert.key ("call" is split into adhan / iqama by prayer time).
    static let keyForModelSound: [String: String] = [
        "metro_door": "metro",
        "doorbell": "doorbell",
        "microwave": "microwave",
        "alarm": "danger",
    ]

    /// Called on the main queue when a sound should be announced.
    var onAlert: (@Sendable (String) -> Void)?
    /// Is this SoundAlert.key switched on? Called on the inference queue.
    var isEnabled: @Sendable (String) -> Bool = { _ in true }

    private let capture = AudioCaptureManager()
    private let runner: SoundModelRunner
    private let engine: DecisionEngine
    private let prayer = PrayerTimes()
    private let transit = TransitDetector()
    private let inference = DispatchQueue(label: "sound.inference")

    init() throws {
        runner = try SoundModelRunner()
        engine = DecisionEngine(config: try ModelConfig.load())
    }

    func start() throws {
        Task { await prayer.refreshIfNeeded() }
        transit.start()
        capture.onWindow = { [weak self] window in
            self?.inference.async { self?.handle(window) }
        }
        try capture.start()
    }

    func stop() {
        capture.stop()
        transit.stop()
    }

    private func handle(_ window: [Float]) {
        guard let out = try? runner.predict(window) else { return }
        let phase = prayer.phase()
        let inVehicle = transit.inVehicle

        let alerts = engine.step(out, enabled: { [self] sound in
            switch sound {
            case "call":
                // adhan / iqama only near prayer time and never on the metro (train noise sounds like the adhan)
                guard let phase, !inVehicle else { return false }
                return isEnabled(phase == .adhan ? "adhan" : "iqama")
            case "metro_door":
                return inVehicle && isEnabled("metro")
            default:
                guard let key = Self.keyForModelSound[sound] else { return false }
                return isEnabled(key)
            }
        })

        for alert in alerts {
            let key = alert.sound == "call" ? (phase == .iqama ? "iqama" : "adhan")
                                            : (Self.keyForModelSound[alert.sound] ?? alert.sound)
            DispatchQueue.main.async { self.onAlert?(key) }
        }
    }
}
