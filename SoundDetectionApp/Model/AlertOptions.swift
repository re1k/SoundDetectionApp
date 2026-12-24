import SwiftUI

// بيانات ثابتة لصفحة الإضافة

struct AlertColor {
    let background: Color
    let icon: Color      // لون الأيقونة والنص فوق اللون
    let name: String
}

struct AddIconOption {
    let symbol: String
    let name: String
}

struct AlertCategory {
    let name: String
    let image: String        // اسم الصورة في Assets
    let symbol: String       // أيقونة بديلة إذا ما فيه صورة
    let background: Color
    let foreground: Color
    let colorIndex: Int      // رقم لونها في AlertOptions.colors
    var photo: Data? = nil   // صورة المستخدم للتصنيف الجديد

    var isOther: Bool { name == "اخرى" }
}

enum AlertOptions {
    // من ملف الألوان المعتمد Colors.swift
    static let colors: [AlertColor] = [
        AlertColor(background: AppColors.green, icon: AppColors.greenIcon, name: "أخضر"),
        AlertColor(background: AppColors.purple, icon: AppColors.purpleIcon, name: "بنفسجي"),
        AlertColor(background: AppColors.orange, icon: AppColors.orangeIcon, name: "برتقالي"),
        AlertColor(background: AppColors.blue, icon: AppColors.blueIcon, name: "أزرق"),
        // الصفحة الثانية
        AlertColor(background: AppColors.gray, icon: AppColors.grayIcon, name: "رمادي"),
        AlertColor(background: AppColors.red, icon: AppColors.redIcon, name: "أحمر"),
        AlertColor(background: AppColors.yellow, icon: AppColors.yellowIcon, name: "أصفر"),
        AlertColor(background: AppColors.navy, icon: AppColors.navyIcon, name: "سماوي")
    ]

    // أول 5 في الصفحة الأولى
    static let icons: [AddIconOption] = [
        AddIconOption(symbol: "person.wave.2.fill", name: "شخص يناديك"),
        AddIconOption(symbol: "airplane.departure", name: "إقلاع"),
        AddIconOption(symbol: "airplane.arrival", name: "هبوط"),
        AddIconOption(symbol: "door.tram", name: "أبواب المترو"),
        AddIconOption(symbol: "mecca", name: "الكعبة المشرفة"),
        AddIconOption(symbol: "exclamationmark.triangle.fill", name: "تحذير"),
        AddIconOption(symbol: "bell.and.waves.left.and.right.fill", name: "جرس"),
        AddIconOption(symbol: "microwave.fill", name: "مايكرويف"),
        AddIconOption(symbol: "washer.fill", name: "غسالة")
    ]

    static let patterns: [[CGFloat]] = [
        [6, 12, 18, 14, 8],
        [3, 5, 8, 5, 3],
        [5, 10, 16, 8, 10],
        [8, 14, 20, 16, 10],
        [6, 14, 18, 10, 7],
        [3, 7, 10, 6, 3]
    ]

    static let categories: [AlertCategory] = [
        AlertCategory(name: "الأم", image: "mother", symbol: "figure.stand.dress",
                      background: AppColors.purple, foreground: AppColors.purpleIcon, colorIndex: 1),
        AlertCategory(name: "الأب", image: "father", symbol: "figure.stand",
                      background: AppColors.green, foreground: AppColors.greenIcon, colorIndex: 0),
        AlertCategory(name: "الأخت", image: "sister", symbol: "figure.stand.dress",
                      background: AppColors.orange, foreground: AppColors.orangeIcon, colorIndex: 2),
        AlertCategory(name: "الأخ", image: "brother", symbol: "figure.stand",
                      background: AppColors.blue, foreground: AppColors.blueIcon, colorIndex: 3),
        AlertCategory(name: "الأجهزة المنزلية", image: "appliances", symbol: "washer.fill",
                      background: AppColors.navy, foreground: AppColors.navyIcon, colorIndex: 7),
        AlertCategory(name: "اخرى", image: "other", symbol: "photo.badge.plus",
                      background: AppColors.gray, foreground: AppColors.grayIcon, colorIndex: 4)
    ]
}
