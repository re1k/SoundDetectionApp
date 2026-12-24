import SwiftUI

@main
struct SoundWatchOSApp: App {
    init() { _ = WatchSync.shared }   // listen to the phone

    var body: some Scene {
        WindowGroup {
            WatchRootView()   // waits for alerts from the phone
        }
    }
}
