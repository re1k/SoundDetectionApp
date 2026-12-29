// Target: iPhone only
import WatchConnectivity

// Sends the user's choices to the watch
final class PhoneSync: NSObject, WCSessionDelegate {
    static let shared = PhoneSync()

    // Open the connection
    override init() {
        super.init()
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // Save one alert on the phone, then send everything to the watch
    func save(_ settings: AlertSettings, for alertID: String) {
        var all = AlertSettings.loadAll()
        all[alertID] = settings

        guard let data = try? JSONEncoder().encode(all) else { return }
        UserDefaults.standard.set(data, forKey: "alertSettings")
        try? WCSession.default.updateApplicationContext(["alertSettings": data])
    }

    // Apple requires these three functions
    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        if let data = UserDefaults.standard.data(forKey: "alertSettings") {
            try? session.updateApplicationContext(["alertSettings": data])
        }
    }
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    nonisolated func sessionDidDeactivate(_ session: WCSession) { session.activate() }
}
