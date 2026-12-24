// Target: Watch only
import SwiftUI

// What one alert screen shows: the user's choices, or the normal look
struct WatchAlertViewModel {
    let alert: AlertKind
    private let settings: AlertSettings?   // nil = not chosen yet

    init(alert: AlertKind, data: Data) {
        self.alert = alert
        let all = try? JSONDecoder().decode([String: AlertSettings].self, from: data)
        settings = all?[alert.rawValue]
    }

    var title: String { settings?.title ?? alert.title }

    var background: Color { settings.map { Color($0.color) } ?? alert.background }

    var foreground: Color { alert.foreground }

    var icon: AlertIcon {
        guard let index = settings?.icon, AlertIcon.all.indices.contains(index)
        else { return alert.icon }
        return AlertIcon.all[index]
    }

    // Vibrate a few times
    func vibrate() async {
        let strength = settings?.strength ?? 0.63
        // Weak = 1 time, medium = 2, full = 3
        let times = settings.map { 1 + Int($0.strength * 2) } ?? alert.repeats

        for _ in 0..<times {
            try? await Task.sleep(for: .seconds(1))
            if Task.isCancelled { return }
            await Haptics.play(settings?.pattern ?? 0, strength: strength)
        }
    }
}
