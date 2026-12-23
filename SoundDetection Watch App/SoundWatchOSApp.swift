import SwiftUI

@main
struct SoundWatchOSApp: App {
    init() { _ = WatchSync.shared }   // listen to the phone

    var body: some Scene {
        WindowGroup {
            WatchAlertView(alert: .calling)
        }
    }
}
