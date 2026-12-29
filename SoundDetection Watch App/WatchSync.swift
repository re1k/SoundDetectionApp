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
        guard let data = context["alertSettings"] as? Data else { return }
        UserDefaults.standard.set(data, forKey: "alertSettings")

        Task { @MainActor in
            let all = (try? JSONDecoder().decode([String: AlertSettings].self, from: data)) ?? [:]
            print("Watch received", all.count, "alerts,", data.count, "bytes")
            for (key, s) in all {
                print(key, s.title ?? "-", "image:", s.image ?? "-", "photo bytes:", s.photo?.count ?? 0)
            }
        }
    }

    // The phone heard a sound: show its alert now
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        if let sent = message["date"] as? Double {
            print("delivery seconds:", Date.now.timeIntervalSince1970 - sent)
        }

        guard let key = message["alert"] as? String else { return }
        Task { @MainActor in WatchAlertCenter.shared.receive(key) }
    }
    
    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let key = userInfo["alert"] as? String,
              let time = userInfo["date"] as? Double else { return }
        Task { @MainActor in
            WatchAlertCenter.shared.addToHistory(key, date: Date(timeIntervalSince1970: time))
        }
    }
}


