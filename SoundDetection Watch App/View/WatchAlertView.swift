// Target: Watch only
import SwiftUI

// The alert screen on the watch
struct WatchAlertView: View {

    let alert: AlertKind

    // Updates the screen when the phone sends new choices
    @AppStorage("alertSettings") private var data = Data()

    private var viewModel: WatchAlertViewModel {
        WatchAlertViewModel(alert: alert, data: data)
    }

    var body: some View {
        ZStack {
            AppColors.background

            RoundedRectangle(cornerRadius: 36)
                .fill(viewModel.background)
                .padding(8)
                .blur(radius: 5)

            VStack(spacing: AppDesign.Spacing.medium) {
                AlertIconView(icon: viewModel.icon)
                    .font(.system(size: 52))
                    .frame(height: 60)

                Text(viewModel.title)
                    .font(.system(size: AppDesign.FontSize.medium, weight: .bold))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(viewModel.foreground)
            .padding()
        }
        .ignoresSafeArea()
        .task(id: alert) { await viewModel.vibrate() }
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
