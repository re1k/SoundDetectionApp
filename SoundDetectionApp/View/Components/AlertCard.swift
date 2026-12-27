// Target: iPhone only
import SwiftUI
import SwiftData

// MARK: - مقاسات الكرت
// العبي بالأرقام هنا وشوفي النتيجة في Preview.

enum CardLayout {
    static let cardRadius: CGFloat   = 20    // استدارة الكرت الأبيض
    static let cardPadding: CGFloat  = 10    // المسافة بين الكرت الأبيض والمستطيل الملون

    static let tileHeight: CGFloat   = 110    // ارتفاع المستطيل الملون
    static let tileRadius: CGFloat   = 13    // استدارة المستطيل الملون
    static let iconSize: CGFloat     = 40    // حجم الأيقونة

    static let playSize: CGFloat     = 24    // دائرة زر الفيديو
    static let playInset: CGFloat    = 7     // بعدها عن الزاوية

    static let nameSize: CGFloat     = AppDesign.FontSize.small   // حجم أسماء الكروت (15)
    static let rowPadding: CGFloat   = 12    // المسافة فوق وتحت سطر الاسم
    static let toggleScale: CGFloat  = 0.78  // حجم التوقل

    static let gridSpacing: CGFloat  = AppDesign.Spacing.medium   // بين الكروت (15)
}

// MARK: - ألوان الكرت

extension AlertTheme {
    var background: Color {
        switch self {
        case .yellow: AppColors.yellow
        case .green:  AppColors.green
        case .purple: AppColors.purple
        case .blue:   AppColors.blue
        case .orange: AppColors.orange
        case .red:    AppColors.red
        case .gray:   AppColors.gray
        }
    }

    var iconColor: Color {
        switch self {
        case .yellow: AppColors.yellowIcon
        case .green:  AppColors.greenIcon
        case .purple: AppColors.purpleIcon
        case .blue:   AppColors.blueIcon
        case .orange: AppColors.orangeIcon
        case .red:    AppColors.redIcon
        case .gray:   AppColors.grayIcon
        }
    }
}

extension AlertTheme {
    // Same order as the color circles
    static func picked(_ index: Int, or current: AlertTheme) -> AlertTheme {
        let all: [AlertTheme] = [.yellow, .green, .purple, .blue, .orange, .red, .gray]
        return all.indices.contains(index) ? all[index] : current
    }
}

// MARK: - كرت التنبيه

struct AlertCard: View {
    @Bindable var alert: SoundAlert   // the toggle is saved by SwiftData
    let isEditing: Bool
    let onSelect: () -> Void

    var body: some View {
        VStack(spacing: 0) {

            // المستطيل الملون والأيقونة
            ZStack {
                RoundedRectangle(cornerRadius: CardLayout.tileRadius, style: .continuous)
                    .fill(alert.theme.background)

                if let data = alert.photo, let photo = UIImage(data: data) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .clipShape(Circle())
                } else if UIImage(named: alert.imageName) != nil {
                    Image(alert.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 80)
                } else {
                    AlertIconView(icon: alert.icon)
                        .font(.system(size: CardLayout.iconSize))
                        .foregroundStyle(AlertTheme.picked(alert.colorIndex, or: alert.theme).iconColor)
                }
            }
            .frame(height: CardLayout.tileHeight)

            // زر الفيديو في الزاوية
            .overlay(alignment: .bottomLeading) {
                // Only the built-in alerts have a video
                if !alert.key.hasPrefix("custom-") {
                    Image(systemName: "play.fill")
                        .font(.system(size: CardLayout.playSize * 0.42, weight: .bold))
                        .foregroundStyle(AppColors.teal)
                        .frame(width: CardLayout.playSize, height: CardLayout.playSize)
                        .background(.white.opacity(0.75), in: Circle())
                        .padding(CardLayout.playInset)
                }
            }

            // الاسم والتوقل
            HStack {
                Text(alert.name)
                    .font(.system(size: CardLayout.nameSize, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Toggle(alert.name, isOn: $alert.isOn)
                    .labelsHidden()
                    .tint(AppColors.teal)
                    .environment(\.layoutDirection, .leftToRight)
                    .scaleEffect(CardLayout.toggleScale)
                    .frame(width: 64 * CardLayout.toggleScale, height: 28 * CardLayout.toggleScale)
            }
            .padding(.horizontal, 4)
            .padding(.vertical, CardLayout.rowPadding)
        }
        .padding([.horizontal, .top], CardLayout.cardPadding)
        .background(AppColors.cardBackground,
                    in: RoundedRectangle(cornerRadius: CardLayout.cardRadius, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
        // In edit mode the whole card is one button
        .overlay {
            if isEditing {
                Button(action: onSelect) {
                    Color.clear.contentShape(Rectangle())
                }
                .accessibilityLabel("تعديل \(alert.name)")
            }
        }
    }
}
