// Target: Watch only
import SwiftUI

// All the alerts, with their normal look
enum AlertKind: String, CaseIterable, Identifiable {
    case calling, danger, microwave, prayer, metro

    var id: String { rawValue }

    var title: String {
        switch self {
        case .calling:   "شخص يناديك"
        case .danger:    "الإنذار مبكر"
        case .microwave: "تنبيه المايكروويف"
        case .prayer:    "وقت الاذان"
        case .metro:     "تُغلق الابواب"
        }
    }

    var background: Color {
        switch self {
        case .danger:  Color(hex: "D3645F")
        case .prayer:  Color(hex: "E8DCA4")
        case .metro:   Color(hex: "E2D0FF")
        case .calling, .microwave: Color(hex: "C9E6C4")
        }
    }

    var foreground: Color {
        switch self {
        case .danger:  .white
        case .prayer:  Color(hex: "5E4310")
        case .metro:   Color(hex: "522766")
        case .calling, .microwave: Color(hex: "27581E")
        }
    }

    // How many times to vibrate if the user didn't choose
    var repeats: Int {
        switch self {
        case .danger:                         5
        case .metro:                          3
        case .calling, .microwave:            2
        case .prayer:                         1
        }
    }
}

// The alert screen on the watch
struct WatchAlertView: View {

    let alert: AlertKind

    // Updates the screen when the phone sends new choices
    @AppStorage("alertSettings") private var data = Data()

    // The user's choices for this alert (nil = not chosen)
    private var settings: AlertSettings? {
        let all = try? JSONDecoder().decode([String: AlertSettings].self, from: data)
        return all?[alert.rawValue]
    }

    var body: some View {
        ZStack {
            AppColors.background

            // Colored card: user's color, or the normal one
            RoundedRectangle(cornerRadius: 36)
                .fill(settings.map { Color($0.color) } ?? alert.background)
                .padding(8)
                .blur(radius: 5)

            VStack(spacing: AppDesign.Spacing.medium) {
                icon
                    .font(.system(size: 52))
                    .frame(height: 60)

                Text(alert.title)
                    .font(.system(size: AppDesign.FontSize.medium, weight: .bold))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(settings == nil ? alert.foreground : .black)
            .padding()
        }
        .ignoresSafeArea()
        .task(id: alert) { await vibrate() }
    }

    // Vibrate a few times
    private func vibrate() async {
        // Slider: 0 to 1 becomes 1 to 3 times
        let times = settings.map { 1 + Int($0.strength * 2) } ?? alert.repeats

        for _ in 0..<times {
            try? await Task.sleep(for: .seconds(1))
            if Task.isCancelled { return }
            await Haptics.play(settings?.pattern ?? 0)
        }
    }

    // User's icon, or the normal one
    @ViewBuilder
    private var icon: some View {
        if let settings, AlertIcon.all.indices.contains(settings.icon) {
            AlertIconView(icon: AlertIcon.all[settings.icon])
        } else {
            switch alert {
            case .calling:   Image(systemName: "person.wave.2.fill")
            case .danger:    Image(systemName: "exclamationmark.triangle.fill")
            case .microwave: Image(systemName: "microwave.fill")
            case .metro:     AlertIconView(icon: .trainDoor)
            case .prayer:
                Image(systemName: "mecca")   // from the watch app's Assets
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
            }
        }
    }
}

// Swipe to see all the alerts
#Preview {
    TabView {
        ForEach(AlertKind.allCases) { kind in
            WatchAlertView(alert: kind)
        }
    }
}
