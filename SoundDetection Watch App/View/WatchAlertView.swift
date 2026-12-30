import SwiftUI
import WatchKit

// The alert screen on the watch
struct WatchAlertView: View {

    let alert: AlertKind

    // Updates the screen when the phone sends new choices
    @AppStorage("alertSettings") private var data = Data()
    @Environment(\.dynamicTypeSize) private var typeSize

    private var viewModel: WatchAlertViewModel {
        let current = WatchAlertCenter.shared.current
        return WatchAlertViewModel(alert: alert,
                                   key: current?.kind == alert ? current?.key : nil,
                                   data: data)
    }

    // Picture size follows the watch size
    private var pictureSize: CGFloat {
        var ratio: CGFloat = viewModel.photo == nil ? 0.55 : 0.68
        if typeSize.isAccessibilitySize { ratio *= 0.7 }
        return WKInterfaceDevice.current().screenBounds.width * ratio
    }
    var body: some View {
        ZStack {
            AppColors.background

            RoundedRectangle(cornerRadius: 36)
                .fill(viewModel.background)
                .padding(8)
                .blur(radius: 5)

            VStack(spacing: AppDesign.Spacing.small) {
                WatchAlertPicture(viewModel: viewModel, size: pictureSize)

                Text(viewModel.title)
                    .font(.system(size: AppDesign.FontSize.medium, weight: .bold))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }
            .foregroundStyle(viewModel.foreground)
            .padding()
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(viewModel.title)
        .accessibilityHint("اضغط للرجوع إلى القائمة")
        .accessibilityAddTraits(.isButton)
        .task(id: WatchAlertCenter.shared.current?.id) {
            await viewModel.vibrate()
        }
    }
}

// Photo, asset image, question mark, or icon: used by the alert screen and the list
struct WatchAlertPicture: View {
    let viewModel: WatchAlertViewModel
    let size: CGFloat

    // أيقونات الكلمات (نفس اللي في الآيفون)
    private let wordSymbols = [
        "word_mama": "figure.stand.dress",
        "word_baba": "figure.stand",
        "word_watchout": "exclamationmark.octagon.fill",
        "word_come": "hand.wave.fill",
        "word_help": "figure.fall",
        "questionmark": "questionmark"
    ]

    var body: some View {
        Group {
            if let data = viewModel.photo, let photo = UIImage(data: data) {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else if UIImage(named: viewModel.image) != nil {
                Image(viewModel.image)
                    .resizable()
                    .scaledToFit()
            } else if let symbol = wordSymbols[viewModel.image] {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.7, weight: .bold))
            } else {
                AlertIconView(icon: viewModel.icon)
                    .font(.system(size: size * 0.8))
            }
        }
        .frame(width: size, height: size)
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
