import SwiftUI

// MARK: - أدوات سهولة الوصول المشتركة

/// يحول مقاس التصميم إلى أقرب نمط خط من Apple، عشان يدعم Dynamic Type بالكامل
private func textStyle(for size: CGFloat) -> Font.TextStyle {
    switch size {
    case 31...:     .largeTitle   // 34
    case 25..<31:   .title        // 28
    case 21..<25:   .title2       // 22
    case 18..<21:   .title3       // 20
    case 16.5..<18: .body         // 17
    case 15.5..<16.5: .callout    // 16
    case 14..<15.5: .subheadline  // 15
    case 12.5..<14: .footnote     // 13
    case 11.5..<12.5: .caption    // 12
    default:        .caption2     // 11
    }
}

/// إطار حول الخيار المحدد، يطلع بس إذا المستخدم مفعّل "التمييز بدون ألوان"
private struct SelectionOutline<S: Shape>: ViewModifier {
    @Environment(\.accessibilityDifferentiateWithoutColor) private var noColor
    let isSelected: Bool
    let shape: S

    func body(content: Content) -> some View {
        content.overlay {
            if noColor && isSelected {
                shape.stroke(Color.primary, lineWidth: 2)
                    .padding(-3)
            }
        }
    }
}

extension View {
    func appFont(_ size: CGFloat, weight: Font.Weight = .regular) -> some View {
        font(.system(textStyle(for: size), weight: weight))
    }

    func selectionOutline<S: Shape>(_ isSelected: Bool, in shape: S) -> some View {
        modifier(SelectionOutline(isSelected: isSelected, shape: shape))
    }
}

/// VoiceOver يقرأ الرسالة
@MainActor
func announce(_ message: String) {
    AccessibilityNotification.Announcement(message).post()
}

/// قوة الاهتزاز بالكلام بدل النسبة
func strengthWord<V: BinaryFloatingPoint>(_ value: V) -> String {
    switch Double(value) {
    case ..<0.34: "ضعيف"
    case ..<0.67: "متوسط"
    default: "قوي"
    }
}

/// نفس ترتيب دوائر الألوان
func alertColorName(_ index: Int) -> String {
    let names = ["أصفر", "أخضر", "بنفسجي", "أزرق", "برتقالي", "أحمر", "رمادي"]
    return names.indices.contains(index) ? names[index] : "اللون \(index + 1)"
}
