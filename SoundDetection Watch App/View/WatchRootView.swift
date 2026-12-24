import SwiftUI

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
