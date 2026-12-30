import SwiftUI

// MARK: - أدوات سهولة الوصول المشتركة

/// خط بمقاس التصميم، ويكبر مع إعداد "النص الأكبر"
private struct AppFont: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let weight: Font.Weight

    init(size: CGFloat, weight: Font.Weight) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: .body)
        self.weight = weight
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight))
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
        modifier(AppFont(size: size, weight: weight))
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
