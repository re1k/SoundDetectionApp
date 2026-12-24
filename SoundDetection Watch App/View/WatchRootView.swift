// Target: Watch only
//
// The watch's first screen: waits for alerts from the phone and shows each one
// full screen with WatchAlertView (which also plays its vibration).
//

import SwiftUI

/// Alerts received from the phone (WatchSync puts them here).
@MainActor
@Observable
final class WatchAlertCenter {
    static let shared = WatchAlertCenter()

    struct Received: Identifiable {
        let id = UUID()       // new id each time, so the same sound twice vibrates twice
        let kind: AlertKind
        let date = Date.now
    }

    var current: Received?
    var history: [Received] = []

    func receive(_ key: String) {
        guard let kind = AlertKind(rawValue: key) else { return }
        let alert = Received(kind: kind)
        current = alert
        history.insert(alert, at: 0)
        if history.count > 20 { history.removeLast() }
    }
}

struct WatchRootView: View {

    @State private var center = WatchAlertCenter.shared

    var body: some View {
        if let alert = center.current {
            WatchAlertView(alert: alert.kind)
                .id(alert.id)
                .onTapGesture { center.current = nil }   // tap to go back to the list
        } else if center.history.isEmpty {
            VStack(spacing: AppDesign.Spacing.small) {
                Image(systemName: "waveform")
                    .font(.system(size: 40))
                    .foregroundStyle(AppColors.teal)
                Text("بانتظار التنبيهات")
                    .font(.system(size: AppDesign.FontSize.small))
            }
        } else {
            List(center.history) { alert in
                HStack {
                    AlertIconView(icon: alert.kind.icon).foregroundStyle(alert.kind.foreground)
                    VStack(alignment: .leading) {
                        Text(alert.kind.title)
                        Text(alert.date, style: .time)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .onTapGesture { center.current = alert }
            }
            .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

#Preview {
    WatchRootView()
}
