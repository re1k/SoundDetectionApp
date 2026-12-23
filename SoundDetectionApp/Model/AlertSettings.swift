// Target: iPhone AND Watch (check both)
import SwiftUI

// What the user chose for one alert
struct AlertSettings: Codable {
    var pattern: Int            // which vibration button (0 to 5)
    var icon: Int               // position in AlertIcon.all
    var color: Color.Resolved   // a color we can save and send
    var strength: Double        // slider value (0 to 1)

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

    static let all: [AlertIcon] = [
        .symbol("person.wave.2.fill"),                  // calling
        .symbol("exclamationmark.triangle.fill"),       // danger
        .symbol("washer.fill"),                         // laundry
        .symbol("microwave.fill"),                      // microwave
        .trainDoor,                                     // metro
        .symbol("bell.and.waves.left.and.right.fill"),  // doorbell
        .symbol("car.fill")                             // car
    ]
}

// Draws one icon
struct AlertIconView: View {
    let icon: AlertIcon

    var body: some View {
        Group {
            switch icon {
            case .symbol(let name):
                Image(systemName: name)
            case .trainDoor:
                HStack(alignment: .bottom, spacing: 1) {
                    Image(systemName: "door.left.hand.closed")
                    Image(systemName: "tram.fill").scaleEffect(0.65, anchor: .bottom)
                }
            }
        }
        // Don't mirror the drawing in Arabic
        .environment(\.layoutDirection, .leftToRight)
    }
}
