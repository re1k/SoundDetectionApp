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
                HStack(alignment: .bottom, spacing: 1) {
                    Image(systemName: "door.left.hand.closed")
                    Image(systemName: "tram.fill").scaleEffect(0.65, anchor: .bottom)
                }
            }
        }
        // Don't mirror the drawing in Arabic
        .environment(\.layoutDirection, .leftToRight)
    }
}
