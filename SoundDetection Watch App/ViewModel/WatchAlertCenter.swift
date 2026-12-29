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
        var date = Date.now
    }

    var current: Received?
    var history: [Received] = []
    private var vibration: Task<Void, Never>?

    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }
    
    
    // يضيف للقائمة بس، بدون اهتزاز
    func addToHistory(_ key: String, date: Date) {
        guard AlertKind(rawValue: key) != nil || AlertSettings.loadAll()[key] != nil else { return }
        history.append(Received(kind: AlertKind(rawValue: key) ?? .calling, key: key, date: date))
        history.sort { $0.date > $1.date }
        history = Array(history.prefix(20))
    }

    func receive(_ key: String) {
        print("Watch got key: \(key), app state \(WKApplication.shared().applicationState.rawValue)")
        let fallback: AlertKind? = key.hasPrefix("custom-") ? .calling : nil
        guard let kind = AlertKind(rawValue: key) ?? fallback else { return }

        let alert = Received(kind: kind, key: key)
        current = alert
        history.insert(alert, at: 0)
        if history.count > 20 { history.removeLast() }

        let active = WKApplication.shared().applicationState == .active
        let running = AppDelegate.session?.state == .running

        // التطبيق مو شغال أبداً: إشعار باهتزاز عادي
        if !active && !running {
            let content = UNMutableNotificationContent()
            content.title = AlertSettings.loadAll()[key]?.title ?? kind.title
            content.sound = .default
            content.categoryIdentifier = "SOUND_ALERT"
            content.userInfo = ["alert": key]
            UNUserNotificationCenter.current().add(
                UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
        }

        // التطبيق شغال: نمطك المحفوظ
        if active || running {
            vibration?.cancel()
            let model = WatchAlertViewModel(alert: kind, key: key,
                data: UserDefaults.standard.data(forKey: "alertSettings") ?? Data())
            vibration = Task { await model.vibrate() }
        }
    }
}

// The iPhone launches the watch app here; the workout session keeps it running
final class AppDelegate: NSObject, WKApplicationDelegate {
    static var session: HKWorkoutSession?
    private let store = HKHealthStore()

    func handle(_ config: HKWorkoutConfiguration) {
        Task { @MainActor in
            guard Self.session == nil || Self.session?.state == .ended else { return }
            do {
                try await store.requestAuthorization(toShare: [.workoutType()], read: [])
                Self.session = try HKWorkoutSession(healthStore: store, configuration: config)
                Self.session?.startActivity(with: .now)
                print("Workout session started")
            } catch { print("Session failed:", error) }
        }
    }
}


