//
//  DetectionController.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  Starts listening, keeps the detector in sync with the cards' toggles,
//  and forwards each alert to the watch.
//

import SwiftUI
import SwiftData

@MainActor
@Observable
final class DetectionController {

    static let shared = DetectionController()

    enum State: Equatable { case idle, listening, failed(String) }

    private(set) var state: State = .idle
    private(set) var lastAlert: (title: String, date: Date)?
    private(set) var lastHeard = ""   // what Voho heard, for testing

    /// Hidden test mode (long-press the status bar): adhan/iqama at any time, metro doors without riding.
    var isTestMode = UserDefaults.standard.bool(forKey: "detectionTestMode") {
        didSet {
            UserDefaults.standard.set(isTestMode, forKey: "detectionTestMode")
            testFlag.set(isTestMode)
        }
    }

    private var detector: SoundDetector?
    private var titles: [String: String] = [:]   // key -> card name, for the watch / notification
    @ObservationIgnored private let enabled = EnabledKeys()
    @ObservationIgnored private let testFlag = Flag()

    /// Called by the home screen whenever the cards change.
    func update(from alerts: [SoundAlert]) {
        enabled.set(Set(alerts.filter(\.isOn).map(\.key)))
        titles = Dictionary(alerts.map { ($0.key, $0.name) }, uniquingKeysWith: { a, _ in a })

        // Name alerts that are switched on
        let named = alerts.filter { $0.isOn && !$0.spokenNames.isEmpty }
        NameSpotter.shared.setNames(
            Dictionary(named.map { ($0.key, $0.spokenNames) }, uniquingKeysWith: { a, _ in a }))
    }

    func start() {
        guard state != .listening else { return }
        do {
            if detector == nil { detector = try SoundDetector() }
            let enabled = self.enabled
            let testFlag = self.testFlag
            testFlag.set(isTestMode)
            detector?.isEnabled = { key in enabled.contains(key) }
            detector?.isTestMode = { testFlag.value }
            detector?.onAlert = { [weak self] key in          // delivered on the main queue
                MainActor.assumeIsolated { self?.handle(key) }
            }
            try detector?.start()
            NameSpotter.shared.start(
                onText: { [weak self] text in
                    Task { @MainActor in self?.lastHeard = text }
                },
                onMatch: { [weak self] key in
                    Task { @MainActor in self?.handle(key) }
                })
            AlertSender.requestNotificationPermission()
            state = .listening
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func stop() {
        detector?.stop()
        NameSpotter.shared.stop()
        state = .idle
    }

    private func handle(_ key: String) {
        let title = titles[key] ?? key
        lastAlert = (title, .now)
        AlertSender.send(key: key, title: title)
    }
}

/// Thread-safe set of switched-on keys, read from the audio thread.
nonisolated final class EnabledKeys: @unchecked Sendable {
    private let lock = NSLock()
    private var keys: Set<String> = []
    func set(_ new: Set<String>) { lock.withLock { keys = new } }
    func contains(_ key: String) -> Bool { lock.withLock { keys.contains(key) } }
}

/// Thread-safe Bool, read from the audio thread.
nonisolated final class Flag: @unchecked Sendable {
    private let lock = NSLock()
    private var on = false
    func set(_ new: Bool) { lock.withLock { on = new } }
    var value: Bool { lock.withLock { on } }
}
