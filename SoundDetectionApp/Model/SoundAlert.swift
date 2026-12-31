// Target: iPhone only
import Foundation
import SwiftData

// Which card colors an alert uses on the home page
enum AlertTheme: String {
    case yellow, green, purple, blue, orange, red, gray
}

// One alert, saved with SwiftData
@Model
final class SoundAlert {
    @Attribute(.unique) var key: String   // same name the watch uses
    var name: String
    var themeName: String
    var sortOrder: Int
    var isOn: Bool
    var pattern: Int
    var iconIndex: Int
    var colorIndex: Int
    var strength: Double
    var spokenNames: [String] = []   // name + nicknames; empty for sound alerts
    var imageName: String = ""       // category picture in Assets
    var photo: Data? = nil           // the user's own picture

    init(key: String, name: String, theme: AlertTheme, sortOrder: Int, iconIndex: Int) {
        self.key = key
        self.name = name
        self.themeName = theme.rawValue
        self.sortOrder = sortOrder
        self.isOn = true
        self.pattern = 0
        self.iconIndex = iconIndex
        self.colorIndex = -1   // -1 = same color as the home card
        self.strength = 0.63
    }

    var theme: AlertTheme { AlertTheme(rawValue: themeName) ?? .gray }

    var icon: AlertIcon {
        AlertIcon.all.indices.contains(iconIndex) ? AlertIcon.all[iconIndex] : AlertIcon.all[0]
    }

    /// Default alerts that were taken out of the app; saved copies are deleted (HomeViewModel.seedIfNeeded)
    static let retiredKeys: Set<String> = ["doorbell"]   // 2026-12-31: user removed the doorbell

    // The alerts the app starts with
    static func defaults() -> [SoundAlert] {
        [
            SoundAlert(key: "adhan", name: "وقت الأذان", theme: .yellow, sortOrder: 0, iconIndex: 7),
            SoundAlert(key: "iqama", name: "وقت الإقامة", theme: .green, sortOrder: 1, iconIndex: 7),
            SoundAlert(key: "metro", name: "أبواب القطار تُغلق", theme: .purple, sortOrder: 2, iconIndex: 4),
            SoundAlert(key: "danger", name: "الإنذار المبكر", theme: .red, sortOrder: 3, iconIndex: 1),
            SoundAlert(key: "microwave", name: "المايكرويف", theme: .gray, sortOrder: 4, iconIndex: 3),
            SoundAlert(key: "email", name: "إيميل جديد", theme: .blue, sortOrder: 5, iconIndex: 8)
        ]
    }
}
