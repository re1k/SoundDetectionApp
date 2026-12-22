import SwiftUI

struct AlertView: View {

    var title = "شخص يناديك"
    var icon = "questionmark.square"
    var color = AppColors.watchBlue

    @State private var vibrate = false

    var body: some View {
        ZStack {
            color.ignoresSafeArea()

            VStack(spacing: AppDesign.Spacing.medium) {
                Image(systemName:  icon)
                    .font(.system(size: 60))

                Text(title)
                    .font(.system(size: AppDesign.FontSize.medium, weight: .bold))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(AppColors.watchText)
            .padding()
        }
        .sensoryFeedback(.warning, trigger: vibrate)
        .onAppear { vibrate.toggle() }
    }
}

#Preview {
    AlertView()
}
