//
//  HomeView.swift
//  SoundDetectionApp — IPhone/View
//
//  الصفحة الرئيسية: تصميم الواجهة فقط، بدون لوجيك.
//

import SwiftUI

// MARK: - مقاسات الكرت
// العبي بالأرقام هنا وشوفي النتيجة في Preview.

private enum CardLayout {
    static let cardRadius: CGFloat   = 20    // استدارة الكرت الأبيض
    static let cardPadding: CGFloat  = 10    // المسافة بين الكرت الأبيض والمستطيل الملون

    static let tileHeight: CGFloat   = 88    // ارتفاع المستطيل الملون
    static let tileRadius: CGFloat   = 13    // استدارة المستطيل الملون
    static let iconSize: CGFloat     = 40    // حجم الأيقونة

    static let playSize: CGFloat     = 24    // دائرة زر الفيديو
    static let playInset: CGFloat    = 7     // بعدها عن الزاوية

    static let nameSize: CGFloat     = AppDesign.FontSize.small   // حجم أسماء الكروت (15)
    static let rowPadding: CGFloat   = 12    // المسافة فوق وتحت سطر الاسم
    static let toggleScale: CGFloat  = 0.78  // حجم التوقل

    static let gridSpacing: CGFloat  = AppDesign.Spacing.medium   // بين الكروت (15)
}

// MARK: - الصفحة الرئيسية

struct HomeView: View {

    private let columns = [
        GridItem(.flexible(), spacing: CardLayout.gridSpacing),
        GridItem(.flexible(), spacing: CardLayout.gridSpacing),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: CardLayout.gridSpacing) {

                    AlertCard(name: "وقت الأذان",
                              icon: Image(systemName: "mecca"),
                              background: AppColors.yellow, iconColor: AppColors.yellowIcon)

                    AlertCard(name: "وقت الإقامة",
                              icon: Image(systemName: "mecca"),
                              background: AppColors.green, iconColor: AppColors.greenIcon)

                    AlertCard(name: "تُغلق الأبواب",
                              icon: Image(systemName: "door.left.hand.closed"),
                              extraIcon: Image(systemName: "tram.fill"),
                              background: AppColors.purple, iconColor: AppColors.purpleIcon)

                    AlertCard(name: "شخص يناديك",
                              icon: Image(systemName: "person.wave.2.fill"),
                              background: AppColors.blue, iconColor: AppColors.blueIcon)

                    AlertCard(name: "جرس المنزل",
                              icon: Image(systemName: "bell.and.waves.left.and.right.fill"),
                              background: AppColors.orange, iconColor: AppColors.orangeIcon)

                    AlertCard(name: "الإنذار المبكر",
                              icon: Image(systemName: "exclamationmark.triangle.fill"),
                              background: AppColors.red, iconColor: AppColors.redIcon)

                    AlertCard(name: "انتهى الغسيل",
                              icon: Image(systemName: "washer.fill"),
                              background: AppColors.navy, iconColor: AppColors.navyIcon)

                    AlertCard(name: "تنبيه الفرن",
                              icon: Image(systemName: "microwave.fill"),
                              background: AppColors.gray, iconColor: AppColors.grayIcon)
                }
                .padding(.horizontal, AppDesign.Spacing.medium)
                .padding(.vertical, AppDesign.Spacing.small)
            }
            .background(AppColors.background)
            .navigationTitle("الرئيسية")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                // العنوان في الوسط
                ToolbarItem(placement: .principal) {
                    Text("الرئيسية")
                        .font(AppDesign.Fonts.bold)
                        .foregroundStyle(AppColors.primaryText)
                }
                // زر الإعدادات
                ToolbarItem(placement: .navigation) {
                    Button("الإعدادات", systemImage: "slider.horizontal.3") { }
                }
                // زر الإضافة
                ToolbarItem(placement: .primaryAction) {
                    Button("إضافة تنبيه", systemImage: "plus") { }
                }
            }
            .tint(AppColors.teal)
        }
    }
}

// MARK: - كرت التنبيه

private struct AlertCard: View {
    let name: String
    let icon: Image
    var extraIcon: Image? = nil      // أيقونة ثانية صغيرة (مثل القطار)
    let background: Color
    let iconColor: Color

    @State private var isOn = true   // حالة التوقل: يبدأ مفعّل

    var body: some View {
        VStack(spacing: 0) {

            // المستطيل الملون والأيقونة
            ZStack {
                RoundedRectangle(cornerRadius: CardLayout.tileRadius, style: .continuous)
                    .fill(background)

                HStack(alignment: .bottom, spacing: 6) {
                    icon
                    if let extraIcon {
                        extraIcon
                            .font(.system(size: CardLayout.iconSize * 0.6))
                    }
                }
                .font(.system(size: CardLayout.iconSize))
                .foregroundStyle(iconColor)
                .environment(\.layoutDirection, .leftToRight)
            }
            .frame(height: CardLayout.tileHeight)

            // زر الفيديو في الزاوية
            .overlay(alignment: .bottomLeading) {
                Image(systemName: "play.fill")
                    .font(.system(size: CardLayout.playSize * 0.42, weight: .bold))
                    .foregroundStyle(AppColors.teal)
                    .frame(width: CardLayout.playSize, height: CardLayout.playSize)
                    .background(.white.opacity(0.75), in: Circle())
                    .padding(CardLayout.playInset)
            }

            // الاسم والتوقل
            HStack {
                Text(name)
                    .font(.system(size: CardLayout.nameSize, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Toggle(name, isOn: $isOn)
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
    }
}

// MARK: - المعاينة

#Preview {
    HomeView()
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
}

