// Target: iPhone only
import SwiftUI

// Makes a view float and shake while editing
private struct CardShake: ViewModifier {
    let isActive: Bool
    let direction: Double   // 1 or -1, so neighbors move differently

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // nonisolated: the animation can read it from any thread
    private nonisolated struct Pose {
        var angle = 0.0
        var lift = 0.0
    }

    func body(content: Content) -> some View {
        // Copy the values first, so the closure never touches self
        let isOn = isActive && !reduceMotion
        let direction = direction

        return content.keyframeAnimator(initialValue: Pose(), repeating: isOn) { @Sendable view, pose in
            view
                .rotationEffect(.degrees(isOn ? pose.angle * direction : 0))
                .offset(y: isOn ? pose.lift : 0)
        } keyframes: { @Sendable _ in
            KeyframeTrack(\.angle) {   // SHAKE
                CubicKeyframe(2, duration: 0.07)
                CubicKeyframe(-2, duration: 0.14)
                CubicKeyframe(0, duration: 0.07)
            }
            KeyframeTrack(\.lift) {    // FLOAT
                CubicKeyframe(-2, duration: 0.07)
                CubicKeyframe(0, duration: 0.14)
                CubicKeyframe(0, duration: 0.07)
            }
        }
    }
}

extension View {
    func jiggle(_ isActive: Bool, direction: Double) -> some View {
        modifier(CardShake(isActive: isActive, direction: direction))
    }
}

// MARK: - Preview
#Preview {
    @Previewable @State var isEditing = true

    VStack(spacing: 40) {
        HStack(spacing: 15) {
            ForEach(0..<2, id: \.self) { index in
                RoundedRectangle(cornerRadius: 20)
                    .fill(index == 0 ? AppColors.blue : AppColors.orange)
                    .frame(width: 160, height: 140)
                    .jiggle(isEditing, direction: index == 0 ? 1 : -1)
            }
        }

        Button(isEditing ? "تم" : "تعديل") {
            isEditing.toggle()
        }
        .buttonStyle(.borderedProminent)
        .tint(AppColors.teal)
    }
}
