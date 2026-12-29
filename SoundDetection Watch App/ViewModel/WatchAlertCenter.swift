import HealthKit
import UserNotifications
import WatchKit

@MainActor
@Observable
final class WatchAlertCenter {
    static let shared = WatchAlertCenter()

    struct Received: Identifiable {
        let id = UUID()
        let kind: AlertKind
        let key: String
        let date = Date.now
    }

    var current: Received?
    var history: [Received] = []

    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func receive(_ key: String) {
        print("Watch got key: \(key), app state \(WKApplication.shared().applicationState.rawValue)")
        let fallback: AlertKind? = key.hasPrefix("custom-") ? .calling : nil
        guard let kind = AlertKind(rawValue: key) ?? fallback else { return }

        let alert = Received(kind: kind, key: key)
        current = alert
        history.insert(alert, at: 0)
        if history.count > 20 { history.removeLast() }

        // When the app is open, the alert screen plays the chosen pattern.
        // When it isn't, a watch notification does the buzz.
        if WKApplication.shared().applicationState != .active {
            let content = UNMutableNotificationContent()
            content.title = AlertSettings.loadAll()[key]?.title ?? kind.title
            content.sound = .default
            content.categoryIdentifier = "SOUND_ALERT"
            content.userInfo = ["alert": key]
            UNUserNotificationCenter.current().add(
                UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
        }
    }
}

// The iPhone launches the watch app here; the workout session keeps it running
final class AppDelegate: NSObject, WKApplicationDelegate {
    private let store = HKHealthStore()
    private var session: HKWorkoutSession?

    func handle(_ config: HKWorkoutConfiguration) {
        Task { @MainActor in
            guard session == nil || session?.state == .ended else { return }
            do {
                try await store.requestAuthorization(toShare: [.workoutType()], read: [])
                session = try HKWorkoutSession(healthStore: store, configuration: config)
                session?.startActivity(with: .now)
                print("Workout session started")
            } catch { print("Session failed:", error) }
        }
    }
}
