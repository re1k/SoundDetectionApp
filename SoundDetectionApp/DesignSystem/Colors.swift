import SwiftUI

enum AppColors {

    // MARK: - Main Colors

    static let teal = Color(hex: "00777D")
    static let background = Color(hex: "F4FAFA")
    static let cardBackground = Color.white

    // MARK: - Preview Colors

    static let previewBackground = Color(hex: "D6F2F3")

    // MARK: - Watch Colors

    static let watchBlue = Color(hex: "A8E0F5")
    static let watchOrange = Color(hex: "FFC9AC")
    static let watchPurple = Color(hex: "DFC3FF")
    static let watchGreen = Color(hex: "B6E4BB")

    static let watchColors: [Color] = [
        watchBlue,
        watchOrange,
        watchPurple,
        watchGreen
    ]

    // MARK: - Text Colors

    static let primaryText = Color(hex: "444444")
    static let watchText = Color(hex: "00568A")

    // MARK: - Other Colors

    static let lightTeal = Color(hex: "D6E9E9")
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
