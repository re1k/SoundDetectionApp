// Target: iPhone only
import SwiftUI
import SwiftData

@Observable
@MainActor
final class EditSoundViewModel {
    // Draft values: nothing is stored until the user taps Save
    var strength: Double
    var selectedPattern: Int
    var selectedColor: Int
    var selectedIcon: Int
    var showsSaveError = false

    /// اسم التنبيه (مسودة): يتغير بس في تنبيهات المستخدم
    var name: String

    private let alert: SoundAlert

    let patterns = EditOptions.patterns
    let colors = EditOptions.colors
    let icons = AlertIcon.all

    /// التنبيهات الأساسية (اللي لها مقطع) اسمها ثابت، وتنبيهات المستخدم اسمها يتغير
    var canRename: Bool { !SignVideo.exists(for: alert.key) }

    /// الاسم بدون مسافات زايدة
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// ما ينحفظ تنبيه اسمه فاضي
    var canSave: Bool { !canRename || !trimmedName.isEmpty }

    var title: String { canRename && !trimmedName.isEmpty ? trimmedName : alert.name }
    var theme: AlertTheme { .picked(selectedColor, or: alert.theme) }
    var watchColor: Color {
        selectedColor == -1 ? alert.theme.background : colors[selectedColor]
    }

    init(alert: SoundAlert) {
        self.alert = alert
        name = alert.name
        strength = alert.strength
        selectedPattern = alert.pattern
        selectedColor = EditOptions.colors.indices.contains(alert.colorIndex)
            ? alert.colorIndex
            : EditOptions.colors.firstIndex(of: alert.theme.background) ?? 0
        selectedIcon = AlertIcon.all.indices.contains(alert.iconIndex) ? alert.iconIndex : 0
    }

    // Save on the phone, then send to the watch
    func save(context: ModelContext, environment: EnvironmentValues) -> Bool {
        // Picking a new icon replaces the picture
        if selectedIcon != alert.iconIndex {
            alert.imageName = ""
            alert.photo = nil
        }
        // الاسم الجديد، لتنبيهات المستخدم بس
        if canRename && !trimmedName.isEmpty {
            alert.name = trimmedName
        }
        alert.pattern = selectedPattern
        alert.iconIndex = selectedIcon
        alert.colorIndex = selectedColor
        alert.strength = strength

        do {
            try context.save()
        } catch {
            context.rollback()
            showsSaveError = true
            return false
        }

        let settings = AlertSettings(
            pattern: selectedPattern,
            icon: selectedIcon,
            color: watchColor.resolve(in: environment),
            strength: strength,
            title: alert.name,
            foreground: theme.iconColor.resolve(in: environment),
            image: alert.imageName,
            photo: alert.photo
        )
        PhoneSync.shared.save(settings, for: alert.key)
        return true
    }
}
