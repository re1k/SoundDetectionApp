// Target: Watch only
import SwiftUI

// All the alerts, with their normal look.
// The names must match the `key` values on the phone.
enum AlertKind: String, CaseIterable, Identifiable {
    case adhan, iqama, metro, calling, doorbell, danger, microwave, email

    var id: String { rawValue }

    var title: String {
        switch self {
        case .adhan:     "وقت الأذان"
        case .iqama:     "وقت الإقامة"
        case .metro:     "أبواب القطار تُغلق"
        case .calling:   "شخص يناديك"
        case .doorbell:  "جرس المنزل"
        case .danger:    "الإنذار المبكر"
        case .microwave: "المايكرويف"
        case .email:     "إيميل جديد"
        }
    }

    // Same colors as the home cards on the phone
    var background: Color {
        switch self {
        case .adhan:     AppColors.yellow
        case .iqama:     AppColors.green
        case .metro:     AppColors.purple
        case .calling:   AppColors.blue
        case .doorbell:  AppColors.orange
        case .danger:    AppColors.red
        case .microwave: AppColors.gray
        case .email:     AppColors.blue
        }
    }

    var foreground: Color {
        switch self {
        case .adhan:     AppColors.yellowIcon
        case .iqama:     AppColors.greenIcon
        case .metro:     AppColors.purpleIcon
        case .calling:   AppColors.blueIcon
        case .doorbell:  AppColors.orangeIcon
        case .danger:    AppColors.redIcon
        case .microwave: AppColors.grayIcon
        case .email:     AppColors.blueIcon
        }
    }

    var icon: AlertIcon {
        switch self {
        case .adhan, .iqama: .symbol("mecca")
        case .metro:         .trainDoor
        case .calling:       .symbol("person.wave.2.fill")
        case .doorbell:      .symbol("bell.and.waves.left.and.right.fill")
        case .danger:        .symbol("exclamationmark.triangle.fill")
        case .microwave:     .symbol("microwave.fill")
        case .email:         .symbol("envelope.fill")
        }
    }

    // How many times to vibrate if the user didn't choose
    var repeats: Int {
        switch self {
        case .danger:                        5
        case .metro:                         3
        case .calling, .doorbell, .microwave, .email: 2
        case .adhan, .iqama:                 1
        }
    }
}
