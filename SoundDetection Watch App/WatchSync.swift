// Target: Watch only
import WatchConnectivity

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

    // The phone heard a sound: show its alert now
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let key = message["alert"] as? String else { return }
        Task { @MainActor in WatchAlertCenter.shared.receive(key) }
    }
}


