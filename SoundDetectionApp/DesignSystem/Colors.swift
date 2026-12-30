//
//  Colors.swift
//  SoundDetectionApp — IPhone/DesignSystem
//
//  الباليت المعتمدة: قاعدة 60 / 30 / 10 والألوان الثانوية.
//

import SwiftUI

enum AppColors {

    // MARK: - الألوان الرئيسية (60 / 30 / 10)

    // كل لون فيه نسختين: (لايت، دارك). الدارك للجوال بس، الساعة تاخذ اللايت دايم
    static let teal = Color(light: "00696F", dark: "1F8A90")             // 10% الأزرار والتوقل والخيار المحدد
    static let surface = Color(light: "D5F2F3", dark: "1A3133")          // 30% مساحة الفيديو والمعاينة والأقسام
    static let background = Color(light: "F6FBFB", dark: "0F1717")       // 60% خلفية الصفحات
    static let cardBackground = Color(light: "FFFFFF", dark: "1C2627")

    // MARK: - ألوان ثانوية (خلفية الكرت + لون الأيقونة والنص فوقها)

    static let orange = Color(hex: "FFCFAF")
    static let orangeIcon = Color(hex: "7A2C00")

    static let yellow = Color(hex: "EBDB9E")
    static let yellowIcon = Color(hex: "624200")

    static let green = Color(hex: "C1E7C1")
    static let greenIcon = Color(hex: "045815")

    static let purple = Color(hex: "E5D0FF")
    static let purpleIcon = Color(hex: "592F80")

    static let blue = Color(hex: "BAE0FF")
    static let blueIcon = Color(hex: "004B80")

    static let gray = Color(hex: "D6DBE3")
    static let grayIcon = Color(hex: "414853")

    static let navy = Color(hex: "7CC0D1")
    static let navyIcon = Color(hex: "194E5C")

    static let red = Color(hex: "E35A58")               // الإنذار المبكر فقط
    static let redIcon = Color.white

    // MARK: - ألوان النص

    static let primaryText = Color(light: "444444", dark: "D9DEDE")
    static let title = Color(light: "000000", dark: "FFFFFF")   // العناوين (بدل .black)
    static let watchText = blueIcon

    // MARK: - ألوان أخرى

    static let lightTeal = Color(light: "D6E9E9", dark: "2E4445")  // التوقل وهو متوقف

    // MARK: - أسماء قديمة
    // تبقى عشان ما ينكسر كود زميلاتكم. تشير لنفس ألوان الباليت الجديدة.

    static let previewBackground = surface
    static let watchBlue = blue
    static let watchOrange = orange
    static let watchPurple = purple
    static let watchGreen = green

    static let watchColors: [Color] = [
        blue,
        orange,
        purple,
        green
    ]
}

// MARK: - HEX Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        let value = UInt64(hex, radix: 16) ?? 0

        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            opacity: 1
        )
    }

    /// لون يتغير مع لايت / دارك مود في الجوال.
    /// الساعة ما تتغير: تاخذ نسخة اللايت دايم عشان يبقى شكلها نفسه.
    init(light: String, dark: String) {
        #if os(iOS)
        let lightColor = UIColor(Color(hex: light))
        let darkColor = UIColor(Color(hex: dark))
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? darkColor : lightColor
        })
        #else
        self.init(hex: light)
        #endif
    }
}
