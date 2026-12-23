// Target: Watch only
import WatchKit
import WatchConnectivity

enum Haptics {
    // Same order as the 6 buttons on the phone
    static let patterns: [[WKHapticType]] = [
        [.click, .click, .click],
        [.success],
        [.directionUp, .directionUp],
        [.start, .stop],
        [.retry, .retry],
        [.failure, .failure, .failure]
    ]

    // Vibrate using one pattern
    static func play(_ index: Int) async {
        guard patterns.indices.contains(index) else { return }
        for tap in patterns[index] {
            if Task.isCancelled { return }
            WKInterfaceDevice.current().play(tap)
            try? await Task.sleep(for: .milliseconds(700))   // short gap
        }
    }
}

// Receives the user's choices from the phone
final class WatchSync: NSObject, WCSessionDelegate {
    static let shared = WatchSync()

    // Open the connection
    override init() {
        super.init()
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // Apple requires this function
    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {}

    // New choices arrived: save them on the watch
    nonisolated func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) {
        if let data = context["alertSettings"] as? Data {
            UserDefaults.standard.set(data, forKey: "alertSettings")
        }
    }
}
