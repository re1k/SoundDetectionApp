import SwiftUI
import SwiftData

@main
struct SoundIPhoneApp: App {
    init() { _ = PhoneSync.shared }   // connect to the watch

    @State private var showSplash: Bool = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            showSplash = false
                        }
                    }
                } else {
                    HomeView()
                        .environment(\.layoutDirection, .rightToLeft)
                        .environment(\.locale, Locale(identifier: "ar"))
                }
            }
        }.modelContainer(SampleData.container)
    }
}
