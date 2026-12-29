import SwiftUI
import WatchKit
import UserNotifications

final class AlertNotificationController:
    WKUserNotificationHostingController<AlertNotificationView> {

    private var key = ""

    override var body: AlertNotificationView {
        AlertNotificationView(key: key)
    }

    override func didReceive(_ notification: UNNotification) {
        let content = notification.request.content

        print("WATCH NOTIFICATION RECEIVED")
        print("Category:", content.categoryIdentifier)
        print("UserInfo:", content.userInfo)

        key = content.userInfo["alert"] as? String ?? ""
    }
}

struct AlertNotificationView: View {
    let key: String

    var body: some View {
        let viewModel = WatchAlertViewModel(
            alert: AlertKind(rawValue: key) ?? .calling,
            key: key,
            data: UserDefaults.standard.data(
                forKey: "alertSettings"
            ) ?? Data()
        )

        VStack(spacing: 8) {
            WatchAlertPicture(
                viewModel: viewModel,
                size: 70
            )

            Text(viewModel.title)
                .font(.headline)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(viewModel.foreground)
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            viewModel.background,
            in: RoundedRectangle(cornerRadius: 20)
        )
    }
}
