// Target: Watch only
import WatchKit

enum Haptics {
    private static let short = 600    // milliseconds
    private static let long = 1400

    // One number = one tap, and the number is the wait after it
    static let patterns: [[Int]] = [
        [long],                  // 1:  •
        [short, long],           // 2:  • •
        [short, short, long],    // 3:  • • •
        [long, long],            // 4:  •    •
        [short, long, long],     // 5:  • •    •
        [long, short, long]      // 6:  •    • •
    ]

    // Stronger setting = a heavier feeling tap
    private static func tap(for strength: Double) -> WKHapticType {
        if strength < 0.34 { return .click }          // weak
        if strength < 0.67 { return .directionUp }    // medium
        return .notification                          // strong
    }

    @MainActor
    static func play(_ index: Int, strength: Double) async {
        guard patterns.indices.contains(index) else { return }
        let type = tap(for: strength)

        for wait in patterns[index] {
            if Task.isCancelled { return }
            print("tap at", Date.now.timeIntervalSince1970)
            WKInterfaceDevice.current().play(type)
            try? await Task.sleep(for: .milliseconds(wait))
        }
    }
}
