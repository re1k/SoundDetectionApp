import SwiftUI
import Observation

@MainActor
@Observable
final class AddSoundViewModel {
    var strength = 0.6
    var selectedPattern = 0
    var selectedColor = 3
    var selectedIcon = 0
    var selectedCategory: String?
    var customCategories: [AlertCategory] = []
    var showNewCategory = false

    var color: AlertColor { AlertOptions.colors[selectedColor] }
    var icon: AddIconOption { AlertOptions.icons[selectedIcon] }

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
    func save() {}
}
