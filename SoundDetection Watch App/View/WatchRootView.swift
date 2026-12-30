import SwiftUI

struct WatchRootView: View {

    @State private var center = WatchAlertCenter.shared

    // Updates the list when the phone sends new choices
    @AppStorage("alertSettings") private var data = Data()

    var body: some View {
        Group {
            if let alert = center.current {
                WatchAlertView(alert: alert.kind)
                    .id(alert.id)
                    .onTapGesture { center.current = nil }   // tap to go back to the list
            } else if center.history.isEmpty {
                VStack(spacing: AppDesign.Spacing.small) {
                    Image(systemName: "waveform")
                        .font(.system(size: 40))
                        .foregroundStyle(AppColors.teal)
                        .accessibilityHidden(true)
                    Text("بانتظار التنبيهات")
                        .appFont(AppDesign.FontSize.small)
                }
            } else {
                List(center.history) { alert in
                    let viewModel = WatchAlertViewModel(alert: alert.kind,
                                                        key: alert.key,
                                                        data: data)

                    HStack(spacing: AppDesign.Spacing.small) {
                        WatchAlertPicture(viewModel: viewModel, size: 34)
                            .foregroundStyle(viewModel.foreground)
                            .padding(4)
                            .background(viewModel.background, in: Circle())

                        VStack(alignment: .leading) {
                            Text(viewModel.title)
                            Text(alert.date, style: .time)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onTapGesture { center.current = alert }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(viewModel.title)
                    .accessibilityValue(Text(alert.date, style: .time))
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { center.current = alert }
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

#Preview {
    WatchRootView()
}
