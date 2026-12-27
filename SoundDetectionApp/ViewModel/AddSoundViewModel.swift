import SwiftUI
import SwiftData
import Observation

@MainActor
@Observable
final class AddSoundViewModel {
    var word = ""         // الكلمة اللي ننبه لها
    var alertTitle = ""   // العنوان اللي يطلع بالتنبيه

    var strength = 0.6
    var selectedPattern = 0
    var selectedColor = 3
    var selectedIcon = 0
    var selectedCategory: String?
    var customCategories: [AlertCategory] = []
    var showNewCategory = false
    var showsSaveError = false
    var isNew = false     // المستخدم يضيف كلمة جديدة
    var photo: Data?      // صورة الكلمة الجديدة

    var color: AlertColor { AlertOptions.colors[selectedColor] }
    var icon: AlertIcon { AlertIcon.all[selectedIcon] }   // نفس أيقونات التعديل

    // نفس ترتيب AlertOptions.colors
    private let themes: [AlertTheme] = [.green, .purple, .orange, .blue, .gray, .red, .yellow, .blue]

    private var spokenWord: String {
        word.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // العنوان المكتوب، وإذا فاضي ناخذ اسم البطاقة ثم الكلمة
    var title: String {
        let typed = alertTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !typed.isEmpty { return typed }
        if !isNew, let selectedCategory { return selectedCategory }
        return spokenWord.isEmpty ? "تنبيه جديد" : spokenWord
    }

    var canSave: Bool { selectedCategory != nil && !spokenWord.isEmpty }

    // الكلمات الجاهزة، وكل وحدة معها طرق نطقها
    private let presetWords: [String: [String]] = [
        "ماما": ["ماما", "يمه"],
        "بابا": ["بابا", "يبه"],
        "انتبه": ["انتبه"],
        "تعال": ["تعال", "تعالي"],
        "ساعدني": ["ساعدني", "الحقني"]
    ]

    private var presetCards: [AlertCategory] {
        [("ماما", "word_mama", "figure.stand.dress", 1),
         ("بابا", "word_baba", "figure.stand", 3),
         ("انتبه", "word_watchout", "exclamationmark.octagon.fill", 2),
         ("تعال", "word_come", "hand.wave.fill", 0),
         ("ساعدني", "word_help", "figure.fall", 5)]
            .map { name, image, symbol, index in
                AlertCategory(name: name, image: image, symbol: symbol,
                              background: AlertOptions.colors[index].background,
                              foreground: AlertOptions.colors[index].icon,
                              colorIndex: index, photo: nil)
            }
    }

    // الكلمات الجاهزة، ثم المضافة، ثم "اخرى"
    var allCategories: [AlertCategory] {
        presetCards + customCategories + Array(AlertOptions.categories.suffix(1))
    }

    // البطاقة المختارة، وللكلمة الجديدة صورة المستخدم أو علامة استفهام
    var chosenCategory: AlertCategory? {
        guard isNew else { return allCategories.first { $0.name == selectedCategory } }
        return AlertCategory(name: title, image: "questionmark", symbol: "questionmark",
                             background: color.background, foreground: color.icon,
                             colorIndex: selectedColor, photo: photo)
    }

    func selectIcon(_ index: Int) {
        selectedIcon = index
        selectedCategory = nil   // الساعة ترجع تعرض أيقونة الصف
    }

    func selectCategory(_ category: AlertCategory) {
        isNew = category.isOther
        selectedCategory = category.name   // عشان يطلع التحديد على البطاقة
        word = isNew ? "" : category.name
        alertTitle = ""
        photo = nil
        if !isNew { selectedColor = category.colorIndex }
    }

    func addCategory(name: String, photo: Data) {
        customCategories.append(AlertCategory(
            name: name, image: "", symbol: "photo",
            background: color.background, foreground: color.icon,
            colorIndex: selectedColor, photo: photo))
        selectedCategory = name   // تطلع على الساعة مباشرة
    }

    // MARK: - لسا ما تنفذت
    func playExplanation() {}

    // The watch only accepts small data, so shrink the picture
    private func smallPhoto(_ data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let scale = min(1, 150 / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format)
            .image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
            .jpegData(compressionQuality: 0.6)
    }

    // MARK: - الحفظ
    func save(context: ModelContext, environment: EnvironmentValues) -> Bool {
        guard canSave else { return false }

        do {
            let count = try context.fetchCount(FetchDescriptor<SoundAlert>())
            let alert = SoundAlert(
                key: "custom-\(UUID().uuidString)",
                name: title,
                theme: themes[selectedColor],
                sortOrder: count,
                iconIndex: selectedIcon)
            alert.pattern = selectedPattern
            alert.strength = strength
            alert.spokenNames = presetWords[spokenWord] ?? [spokenWord]
            if let category = chosenCategory {
                alert.imageName = category.image
                alert.photo = category.photo.flatMap(smallPhoto)
            }

            context.insert(alert)
            try context.save()

            let settings = AlertSettings(
                pattern: alert.pattern,
                icon: alert.iconIndex,
                color: alert.theme.background.resolve(in: environment),
                strength: alert.strength,
                title: alert.name,
                foreground: alert.theme.iconColor.resolve(in: environment),
                image: alert.imageName,
                photo: alert.photo)
            PhoneSync.shared.save(settings, for: alert.key)
            return true
        } catch {
            context.rollback()
            showsSaveError = true
            return false
        }
    }
}
