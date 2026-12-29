import SwiftUI

@main
struct SoundWatchOSApp: App {
    init() { _ = WatchSync.shared }   // watch app
    @WKApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        WindowGroup {
            WatchRootView()   // waits for alerts from the phone
        }
        
        WKNotificationScene(controller: AlertNotificationController.self, category: "SOUND_ALERT")
    }
}
