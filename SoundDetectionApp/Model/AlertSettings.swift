// Target: iPhone AND Watch (check both)
import SwiftUI

// What the user chose for one alert. This is what the watch receives.
struct AlertSettings: Codable {
    var pattern: Int            // which vibration button (0 to 5)
    var icon: Int               // position in AlertIcon.all
    var color: Color.Resolved   // a color we can save and send
    var strength: Double        // slider value (0 to 1)
    var title: String?   // optional, so old saved settings still load
    var foreground: Color.Resolved?   // icon and text color
    var image: String?                // category picture in Assets
    var photo: Data?                  // the user's own picture (small)

    // Read the saved settings of all alerts, by alert name
    static func loadAll() -> [String: AlertSettings] {
        guard let data = UserDefaults.standard.data(forKey: "alertSettings"),
              let all = try? JSONDecoder().decode([String: AlertSettings].self, from: data)
        else { return [:] }   // nothing saved yet
        return all
    }
}

// The icons the user can pick
enum AlertIcon: Hashable {
    case symbol(String)   // an Apple SF Symbol
    case trainDoor        // our door + train drawing

    // Only ADD to the end: saved settings remember the position
    static let all: [AlertIcon] = [
        .symbol("person.wave.2.fill"),                  // 0 calling
        .symbol("exclamationmark.triangle.fill"),       // 1 danger
        .symbol("washer.fill"),                         // 2 laundry
        .symbol("microwave.fill"),                      // 3 microwave
        .trainDoor,                                     // 4 metro
        .symbol("bell.and.waves.left.and.right.fill"),  // 5 doorbell
        .symbol("car.fill"),                            // 6 car
        .symbol("mecca"),                               // 7 adhan and iqama
        .symbol("envelope.fill")                        // 8 email
    ]
}

extension AlertIcon {
    /// الاسم اللي يقرأه VoiceOver
    var spokenName: String {
        switch self {
        case .trainDoor:
            "المترو"
        case .symbol(let name):
            switch name {
            case "person.wave.2.fill":                 "مناداة"
            case "exclamationmark.triangle.fill":      "خطر"
            case "washer.fill":                        "الغسالة"
            case "microwave.fill":                     "الميكروويف"
            case "bell.and.waves.left.and.right.fill": "جرس الباب"
            case "car.fill":                           "سيارة"
            case "mecca":                              "الأذان والإقامة"
            case "envelope.fill":                      "إيميل"
            default:                                   "أيقونة التنبيه"
            }
        }
    }
}
