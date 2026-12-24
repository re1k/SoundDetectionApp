// Target: Watch only
import WatchKit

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
