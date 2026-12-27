import SwiftUI
import SwiftData
import Observation

@MainActor
@Observable
final class AddSoundViewModel {
    enum Mode { case sound, name }

    var mode: Mode = .sound
    var userName = ""
    var newNickname = ""
    var nicknames: [String] = []

    var strength = 0.6
    var selectedPattern = 0
    var selectedColor = 3
    var selectedIcon = 0
    var selectedCategory: String?
    var customCategories: [AlertCategory] = []
    var showNewCategory = false
    var showsSaveError = false

    var color: AlertColor { AlertOptions.colors[selectedColor] }
    var icon: AlertIcon { AlertIcon.all[selectedIcon] }   // نفس أيقونات التعديل

    // نفس ترتيب AlertOptions.colors
    private let themes: [AlertTheme] = [.green, .purple, .orange, .blue, .gray, .red, .yellow, .blue]

    // اسم البطاقة في الرئيسية
    var title: String {
        if mode == .name { return namesToDetect.first ?? "" }
        return selectedCategory ?? "تنبيه جديد"
    }

    var canSave: Bool { !title.isEmpty }

    // الاسم والألقاب اللي بنبحث عنها
    var namesToDetect: [String] {
        let name = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? [] : [name] + nicknames
    }

    func addNickname() {
        let nickname = newNickname.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !nickname.isEmpty, !nicknames.contains(nickname) else { return }
        nicknames.append(nickname)
        newNickname = ""
    }

    func removeNickname(_ nickname: String) {
        nicknames.removeAll { $0 == nickname }
    }

    // التصنيفات المضافة تجي قبل "اخرى"
    var allCategories: [AlertCategory] {
        let base = AlertOptions.categories
        return Array(base.dropLast()) + customCategories + Array(base.suffix(1))
    }

    // البطاقة المختارة، أو nil إذا ما فيه
    var chosenCategory: AlertCategory? {
        allCategories.first { $0.name == selectedCategory }
    }

    func selectIcon(_ index: Int) {
        selectedIcon = index
        selectedCategory = nil   // الساعة ترجع تعرض أيقونة الصف
    }

    func selectCategory(_ category: AlertCategory) {
        if category.isOther {
            showNewCategory = true
        } else {
            selectedCategory = category.name
            selectedColor = category.colorIndex
        }
    }

    func addCategory(name: String, photo: Data) {
        customCategories.append(AlertCategory(
            name: name, image: "", symbol: "photo",
            background: color.background, foreground: color.icon,
            colorIndex: selectedColor, photo: photo))
        selectedCategory = name   // تطلع على الساعة مباشرة
    }

    // MARK: - لسا ما تنفذت
    func playRecording() {}
    func startRecording() {}
    func resetRecording() {}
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
        if mode == .name { addNickname() }   // لقب مكتوب وما انضاف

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
            if mode == .name { alert.spokenNames = namesToDetect }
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
