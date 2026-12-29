import SwiftUI
import UIKit
import WatchConnectivity

extension PhoneSync {
    func syncAll(_ alerts: [SoundAlert], environment: EnvironmentValues) {
        let old = AlertSettings.loadAll()
        var all: [String: AlertSettings] = [:]

        for alert in alerts {
            let saved = old[alert.key]
            let background = EditOptions.colors.indices.contains(alert.colorIndex)
                ? EditOptions.colors[alert.colorIndex] : alert.theme.background
            let theme = AlertTheme.picked(alert.colorIndex, or: alert.theme)

            all[alert.key] = AlertSettings(
                pattern: alert.pattern,
                icon: alert.iconIndex,
                color: saved?.color ?? background.resolve(in: environment),
                strength: alert.strength,
                title: alert.name,
                foreground: saved?.foreground ?? theme.iconColor.resolve(in: environment),
                image: alert.imageName.isEmpty ? saved?.image : alert.imageName,
                photo: (alert.photo ?? saved?.photo).flatMap(smallPhoto))
        }

        guard let data = try? JSONEncoder().encode(all) else { return }
        UserDefaults.standard.set(data, forKey: "alertSettings")
        do { try WCSession.default.updateApplicationContext(["alertSettings": data]) }
        catch { print("Sync failed:", error) }
    }

    private func smallPhoto(_ data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let scale = 150 / max(image.size.width, image.size.height)
        guard scale < 1 else { return data }
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        return image.preparingThumbnail(of: size)?.jpegData(compressionQuality: 0.6)
    }
}
