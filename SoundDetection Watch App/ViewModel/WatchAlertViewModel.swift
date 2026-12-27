// Target: Watch only
import SwiftUI

// What one alert screen shows: the user's choices, or the normal look
struct WatchAlertViewModel {
    let alert: AlertKind
    private let settings: AlertSettings?   // nil = not chosen yet

    // key is the phone's alert key; custom alerts have their own
    init(alert: AlertKind, key: String? = nil, data: Data) {
        self.alert = alert
        let all = try? JSONDecoder().decode([String: AlertSettings].self, from: data)
        settings = all?[key ?? alert.rawValue]
    }

    var title: String { settings?.title ?? alert.title }

    var background: Color { settings.map { Color($0.color) } ?? alert.background }

    var foreground: Color { settings?.foreground.map { Color($0) } ?? alert.foreground }

    var photo: Data? { settings?.photo }

    var image: String { settings?.image ?? "" }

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

        for round in 0..<times {
            if round > 0 { try? await Task.sleep(for: .seconds(1)) }
            if Task.isCancelled { return }
            await Haptics.play(settings?.pattern ?? 0, strength: strength)
        }
    }
}
