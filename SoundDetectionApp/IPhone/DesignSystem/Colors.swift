//
//  Colors.swift
//  SoundDetectionApp — IPhone/DesignSystem
//
//  الباليت المعتمدة: قاعدة 60 / 30 / 10 والألوان الثانوية.
//

import SwiftUI

enum AppColors {

    // MARK: - الألوان الرئيسية (60 / 30 / 10)

    static let teal = Color(hex: "00696F")              // 10% الأزرار والتوقل والخيار المحدد
    static let surface = Color(hex: "D5F2F3")           // 30% مساحة الفيديو والمعاينة والأقسام
    static let background = Color(hex: "F6FBFB")        // 60% خلفية الصفحات
    static let cardBackground = Color.white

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

    static let primaryText = Color(hex: "444444")
    static let watchText = blueIcon

    // MARK: - ألوان أخرى

    static let lightTeal = Color(hex: "D6E9E9")         // التوقل وهو متوقف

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
}
