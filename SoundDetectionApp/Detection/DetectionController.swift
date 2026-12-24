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

    private var detector: SoundDetector?
    private var titles: [String: String] = [:]   // key -> card name, for the watch / notification
    @ObservationIgnored private let enabled = EnabledKeys()

    /// Called by the home screen whenever the cards change.
    func update(from alerts: [SoundAlert]) {
        enabled.set(Set(alerts.filter(\.isOn).map(\.key)))
        titles = Dictionary(alerts.map { ($0.key, $0.name) }, uniquingKeysWith: { a, _ in a })
    }

    func start() {
        guard state != .listening else { return }
        do {
            if detector == nil { detector = try SoundDetector() }
            let enabled = self.enabled
            detector?.isEnabled = { key in enabled.contains(key) }
            detector?.onAlert = { [weak self] key in          // delivered on the main queue
                MainActor.assumeIsolated { self?.handle(key) }
            }
            try detector?.start()
            AlertSender.requestNotificationPermission()
            state = .listening
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func stop() {
        detector?.stop()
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
