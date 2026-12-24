// Target: iPhone only
import SwiftUI

// The choices shown on the edit screen
enum EditOptions {
    // Listed right to left, as they appear on screen.
    static let patterns: [[CGFloat]] = [
        [20],                 // •
        [20, 20],             // • •
        [20, 20, 20],         // • • •
        [20, 3, 3, 20],       // •    •
        [20, 20, 3, 3, 20],   // • •    •
        [20, 3, 3, 20, 20]    // •    • •
    ]

    // Same colors as the home cards
    static let colors: [Color] = [
        AppColors.yellow,
        AppColors.green,
        AppColors.purple,
        AppColors.blue,
        AppColors.orange,
        AppColors.red,
        AppColors.gray
    ]
}
