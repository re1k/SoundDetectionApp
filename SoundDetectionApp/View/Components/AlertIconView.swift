// Target: iPhone AND Watch (check both)
import SwiftUI

// Draws one icon
struct AlertIconView: View {
    let icon: AlertIcon

    var body: some View {
        Group {
            switch icon {
            case .symbol(let name):
                Image(systemName: name)
            case .trainDoor:
                // الباب والقطار لاصقين ببعض
                // imageScale يصغر القطار ويصغر مساحته بعد، فما يبقى فراغ جنبه
                HStack(alignment: .bottom, spacing: AlertIconLayout.trainDoorGap) {
                    Image(systemName: "door.left.hand.closed")
                    Image(systemName: "tram.fill")
                        .imageScale(.small)
                }
            }
        }
        // Don't mirror the drawing in Arabic
        .environment(\.layoutDirection, .leftToRight)
    }
}

// MARK: - المسافة بين الباب والقطار
// كل ما صغر الرقم قربوا من بعض (يقبل سالب مثل -2)

enum AlertIconLayout {
    static let trainDoorGap: CGFloat = 0
}
