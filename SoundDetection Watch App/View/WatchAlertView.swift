// Target: Watch only
import SwiftUI
import WatchKit

// The alert screen on the watch
struct WatchAlertView: View {

    let alert: AlertKind

    // Updates the screen when the phone sends new choices
    @AppStorage("alertSettings") private var data = Data()

    private var viewModel: WatchAlertViewModel {
        let current = WatchAlertCenter.shared.current
        return WatchAlertViewModel(alert: alert,
                                   key: current?.kind == alert ? current?.key : nil,
                                   data: data)
    }

    var body: some View {
        ZStack {
            AppColors.background

            RoundedRectangle(cornerRadius: 36)
                .fill(viewModel.background)
                .padding(8)
                .blur(radius: 5)

            VStack(spacing: AppDesign.Spacing.medium) {
                picture
                    .frame(height: 60)

                Text(viewModel.title)
                    .font(.system(size: AppDesign.FontSize.medium, weight: .bold))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(viewModel.foreground)
            .padding()
        }
        .ignoresSafeArea()
        .task(id: WatchAlertCenter.shared.current?.id) {
            await viewModel.vibrate()
        }
    }

    @ViewBuilder private var picture: some View {
        if let data = viewModel.photo, let photo = UIImage(data: data) {
            Image(uiImage: photo)
                .resizable()
                .scaledToFill()
                .frame(width: 60, height: 60)
                .clipShape(Circle())
        } else if UIImage(named: viewModel.image) != nil {
            Image(viewModel.image)
                .resizable()
                .scaledToFit()
        } else {
            AlertIconView(icon: viewModel.icon)
                .font(.system(size: 52))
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
