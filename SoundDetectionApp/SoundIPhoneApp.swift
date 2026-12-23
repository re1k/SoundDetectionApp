import SwiftUI

@main
struct SoundIPhoneApp: App {
    init() { _ = PhoneSync.shared }   // connect to the watch

    var body: some Scene {
        WindowGroup {
            EditSoundView()
        }
    }
}
