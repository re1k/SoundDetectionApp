// Target: iPhone only
import SwiftUI

// The choices shown on the edit screen
enum EditOptions {
    // Listed right to left, as they appear on screen.
    static let patterns: [[CGFloat]] = [
        [7, 14, 22, 16, 10],
        [3, 6, 10, 6, 3],
        [6, 14, 18, 10, 6],
        [8, 16, 22, 16, 8],
        [6, 10, 18, 14, 6],
        [3, 6, 10, 6, 3]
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
