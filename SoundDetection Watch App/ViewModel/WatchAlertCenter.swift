//
//  WatchAlertCenter.swift
//  SoundDetectionApp
//
//  Created by Reem Alharbi on 15/07/1448 AH.
//


@MainActor
@Observable
final class WatchAlertCenter {
    static let shared = WatchAlertCenter()

    struct Received: Identifiable {
        let id = UUID()
        let kind: AlertKind
        let date = Date.now
    }

    var current: Received?
    var history: [Received] = []

    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func receive(_ key: String) {
        guard let kind = AlertKind(rawValue: key) else { return }
        let alert = Received(kind: kind)
        current = alert
        history.insert(alert, at: 0)
        if history.count > 20 { history.removeLast() }

        let state = WKApplication.shared().applicationState
        print("Received \(key), app state \(state.rawValue)")

        if state == .active {
            WKInterfaceDevice.current().play(.notification)   // buzz right away
        } else {
            // App not active: let a watch notification do the buzz
            let content = UNMutableNotificationContent()
            content.title = kind.title
            content.sound = .default
            UNUserNotificationCenter.current().add(
                UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
        }
    }
}