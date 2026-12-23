import SwiftUI
import PhotosUI

struct AddSoundView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var strength = 0.6
    @State private var selectedPattern = 0
    @State private var selectedColor = 3
    @State private var selectedIcon = 0
    @State private var selectedCategory: String? = nil
    @State private var customCategories: [AlertCategory] = []
    @State private var colorPage: Int? = 0
    @State private var iconPage: Int? = 0

    private let teal = AppColors.teal

    // من ملف الألوان المعتمد Colors.swift
    private let alertColors: [Color] = [
        AppColors.green,    // اخضر الي ماتحبونه
        AppColors.purple,   // بنفسجي الي تموتون عليه
        AppColors.orange,
        AppColors.blue,
        // الصفحة الثانية
        AppColors.gray,
        AppColors.red,
        AppColors.yellow,
        AppColors.navy
    ]

    // لون الأيقونة والنص فوق كل لون، بنفس الترتيب
    private let alertIconColors: [Color] = [
        AppColors.greenIcon, AppColors.purpleIcon,
        AppColors.orangeIcon, AppColors.blueIcon,
        AppColors.grayIcon, AppColors.redIcon,
        AppColors.yellowIcon, AppColors.navyIcon
    ]

    private let colorNames = [
        "أخضر", "بنفسجي", "برتقالي", "أزرق",
        "رمادي", "أحمر", "أصفر", "سماوي"
    ]

    // أسماء أيقونات SF Symbols، أول 5 في الصفحة الأولى
    private let icons = [
        "person.wave.2.fill", "airplane.departure", "airplane.arrival",
        "door.tram", "mecca",
        "exclamationmark.triangle.fill", "bell.and.waves.left.and.right.fill",
        "microwave.fill", "washer.fill"
    ]

    private let iconNames = [
        "شخص يناديك", "إقلاع", "هبوط", "أبواب المترو", "الكعبة المشرفة",
        "تحذير", "جرس", "مايكرويف", "غسالة"
    ]

    private let patterns: [[CGFloat]] = [
        [6, 12, 18, 14, 8],
        [3, 5, 8, 5, 3],
        [5, 10, 16, 8, 10],
        [8, 14, 20, 16, 10],
        [6, 14, 18, 10, 7],
        [3, 7, 10, 6, 3]
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                recorderCard
                settingsCard

                AlertBottomView(color: alertColors[selectedColor],
                                iconColor: alertIconColors[selectedColor],
                                icon: icons[selectedIcon],
                                title: iconNames[selectedIcon],
                                selectedCategory: $selectedCategory,
                                customCategories: $customCategories,
                                selectedColor: $selectedColor)
            }
            .padding(.horizontal, 21)
        }
        .background(AppColors.background.ignoresSafeArea())
        .environment(\.layoutDirection, .rightToLeft)
    }

    // MARK: - العنوان
    private var header: some View {
        ZStack {
            Text("اضافه تنبيه")
                .foregroundColor(AppColors.primaryText)
                .font(.title2.bold())

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: AppDesign.FontSize.medium, weight: .medium))
                        .foregroundStyle(AppColors.teal)
                        .frame(width: 44, height: 44)
                        .contentShape(Circle())
                        .glassEffect(.regular.interactive(), in: Circle())
                }
                .accessibilityLabel("رجوع")

                Spacer()

                Button {
                    // TODO: play the explanation video
                } label: {
                    HStack(spacing: AppDesign.Spacing.medium) {
                        Image(systemName: "play.fill")
                            .font(.system(size: AppDesign.FontSize.regular))
                            .foregroundStyle(AppColors.teal)
                        
                        Text("شرح")
                            .font(.system(size: AppDesign.FontSize.small, weight: .semibold))
                            .foregroundStyle(.black)
                    }
                    .frame(width: 88, height: 40)
                    .contentShape(Capsule())
                    .glassEffect(.regular.interactive(), in: Capsule())
                }
            }
        }
        .padding(.top, 8)
    }

    // MARK: - التسجيل
    private var recorderCard: some View {
        VStack(spacing: 8) {
            waveform

            HStack(spacing: 10) {
                smallButton("play.fill", label: "تشغيل")

                Button {
                    // بدء التسجيل
                } label: {
                    Circle()
                        .fill(Color(red: 0.72, green: 0.22, blue: 0.19))
                        .frame(width: 30, height: 30)
                        .padding(7)
                        .background(Circle().fill(AppColors.cardBackground))
                }
                .accessibilityLabel("تسجيل")

                smallButton("arrow.clockwise", label: "إعادة")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.surface)
        )
    }

    private var waveform: some View {
        HStack(spacing: 2.5) {
            ForEach(0..<60, id: \.self) { i in
                // ارتفاع الأعمدة: أطول في المنتصف
                let distance = abs(Double(i) - 29.5) / 30
                let height = 8 + (1 - distance) * 42 * (i % 3 == 0 ? 1 : (i % 2 == 0 ? 0.65 : 0.4))

                Capsule()
                    .fill(teal)
                    .frame(width: 2, height: height)
            }
        }
        .frame(height: 56)
        .accessibilityHidden(true)
    }

    private func smallButton(_ icon: String, label: String) -> some View {
        Button {
            // الإجراء
        } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(teal)
                .frame(width: 32, height: 32)
                .background(Circle().fill(AppColors.cardBackground))
        }
        .accessibilityLabel(label)
    }

    // MARK: - الإعدادات
    private var settingsCard: some View {
        VStack(spacing: 14) {
            strengthSection
            Divider()
            patternSection
            Divider()
            colorSection
            Divider()
            iconSection
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppColors.cardBackground))
    }

    private func sectionTitle(_ title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(title).font(.subheadline)
                .foregroundColor(AppColors.primaryText)
            Spacer()
        }
    }

    private var strengthSection: some View {
        VStack(spacing: 4) {
            sectionTitle("قوة الاهتزاز", icon: "applewatch.radiowaves.left.and.right")

            HStack {
                Text("ضعيف")
                Spacer()
                Text("قوي")
            }
            .font(.caption)
            .foregroundColor(.gray)

            Slider(value: $strength)
                .tint(teal)
                .accessibilityLabel("قوة الاهتزاز")
        }
    }

    private var patternSection: some View {
        VStack(spacing: 10) {
            sectionTitle("نمط الاهتزاز", icon: "water.waves")

            HStack {
                ForEach(patterns.indices, id: \.self) { index in
                    let isSelected = selectedPattern == index

                    Button {
                        selectedPattern = index
                    } label: {
                        HStack(spacing: 2) {
                            ForEach(patterns[index].indices, id: \.self) { bar in
                                Capsule()
                                    .frame(width: 2, height: patterns[index][bar])
                            }
                        }
                        .foregroundColor(isSelected ? .white : .black)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(isSelected ? teal : .clear))
                    }
                    .accessibilityLabel("نمط \(index + 1)")

                    if index < patterns.count - 1 { Spacer(minLength: 0) }
                }
            }
        }
    }

    private var colorSection: some View {
        VStack(spacing: 10) {
            sectionTitle("لون التنبيه", icon: "paintpalette.fill")

            pager(pageCount: 2, current: $colorPage, height: 44) { page in
                HStack(spacing: 32) {
                    ForEach(page * 4 ..< page * 4 + 4, id: \.self) { index in
                        colorButton(index)
                    }
                }
            }
        }
    }

    private func colorButton(_ index: Int) -> some View {
        Button {
            selectedColor = index
        } label: {
            Circle()
                .fill(alertColors[index])
                .frame(width: 28, height: 28)
                .overlay {
                    if selectedColor == index {
                        Circle().strokeBorder(teal, lineWidth: 2)
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(teal)
                    }
                }
        }
        .accessibilityLabel(colorNames[index])
    }

    // MARK: - الأيقونات
    private var iconSection: some View {
        VStack(spacing: 10) {
            sectionTitle("الأيقونة", icon: "photo")

            pager(pageCount: 2, current: $iconPage, height: 44) { page in
                HStack {
                    // الصفحة الأولى من 0 إلى 4، والثانية من 5 إلى 8
                    ForEach(page == 0 ? 0 ..< 5 : 5 ..< 9, id: \.self) { index in
                        iconButton(index)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private func iconButton(_ index: Int) -> some View {
        let isSelected = selectedIcon == index

        return Button {
            selectedIcon = index
            selectedCategory = nil   // الساعة ترجع تعرض أيقونة الصف
        } label: {
            IconView(name: icons[index], size: 19)
            .foregroundColor(isSelected ? .white : .black)
            .frame(width: 40, height: 40)
            .background(Circle().fill(isSelected ? teal : .clear))
        }
        .accessibilityLabel(iconNames[index])
    }

    // MARK: - صفحات تنسحب + النقاط
    private func pager<Content: View>(
        pageCount: Int,
        current: Binding<Int?>,
        height: CGFloat,
        @ViewBuilder content: @escaping (Int) -> Content
    ) -> some View {
        VStack(spacing: 8) {
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(0 ..< pageCount, id: \.self) { page in
                        content(page)
                            .containerRelativeFrame(.horizontal)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: current)
            .scrollIndicators(.hidden)
            .frame(height: height)

            HStack(spacing: 5) {
                ForEach(0 ..< pageCount, id: \.self) { page in
                    Circle()
                        .fill(teal.opacity((current.wrappedValue ?? 0) == page ? 1 : 0.2))
                        .frame(width: 6, height: 6)
                        .onTapGesture {
                            withAnimation { current.wrappedValue = page }
                        }
                }
            }
        }
    }
}

// معلومات كل بطاقة
struct AlertCategory {
    let name: String
    let image: String        // اسم الصورة في Assets
    let symbol: String       // أيقونة بديلة إذا ما فيه صورة
    let background: Color
    let foreground: Color
    let colorIndex: Int      // رقم لونها في alertColors
    var photo: Data? = nil   // صورة المستخدم للتصنيف الجديد
}

struct AlertBottomView: View {
    // تجينا من صفحة الإضافة
    let color: Color
    let iconColor: Color
    let icon: String
    let title: String

    // Binding: نقرأ ونغير قيمة موجودة في صفحة الإضافة
    @Binding var selectedCategory: String?
    @Binding var customCategories: [AlertCategory]
    @Binding var selectedColor: Int

    @State private var showNewCategory = false   // تفتح البوب أب

    private let teal = AppColors.teal

    private let categories: [AlertCategory] = [
        AlertCategory(name: "الأم", image: "mother", symbol: "figure.stand.dress",
                      background: AppColors.purple,
                      foreground: AppColors.purpleIcon,
                      colorIndex: 1),
        AlertCategory(name: "الأب", image: "father", symbol: "figure.stand",
                      background: AppColors.green,
                      foreground: AppColors.greenIcon,
                      colorIndex: 0),
        AlertCategory(name: "الأخت", image: "sister", symbol: "figure.stand.dress",
                      background: AppColors.orange,
                      foreground: AppColors.orangeIcon,
                      colorIndex: 2),
        AlertCategory(name: "الأخ", image: "brother", symbol: "figure.stand",
                      background: AppColors.blue,
                      foreground: AppColors.blueIcon,
                      colorIndex: 3),
        AlertCategory(name: "الأجهزة المنزلية", image: "appliances", symbol: "washer.fill",
                      background: AppColors.navy,
                      foreground: AppColors.navyIcon,
                      colorIndex: 7),
        AlertCategory(name: "اخرى", image: "other", symbol: "photo.badge.plus",
                      background: AppColors.gray,
                      foreground: AppColors.grayIcon,
                      colorIndex: 4)
    ]

    private var allCategories: [AlertCategory] {
        Array(categories.dropLast()) + customCategories + Array(categories.suffix(1))
    }

    var body: some View {
        VStack(spacing: 18) {
            categoriesGrid
            watchPreview
            saveButton
        }
        .padding(.bottom, 16)
        .sheet(isPresented: $showNewCategory) {
            NewCategoryView(existingNames: allCategories.map(\.name)) { name, photo in
                let category = AlertCategory(
                    name: name, image: "", symbol: "photo",
                    background: color, foreground: iconColor,
                    colorIndex: selectedColor, photo: photo)
                customCategories.append(category)
                selectedCategory = name   // تطلع على الساعة مباشرة
            }
            .environment(\.layoutDirection, .rightToLeft)
            .presentationDetents([.height(480)])
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: - البطاقات
    private var categoriesGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(allCategories, id: \.name) { category in
                Button {
                    if category.name == "اخرى" {
                        showNewCategory = true
                    } else {
                        selectedCategory = category.name
                        selectedColor = category.colorIndex
                    }
                } label: {
                    categoryCard(category)
                }
                .accessibilityLabel(category.name)
            }
        }
        .padding(.horizontal, 40)
        .padding(.vertical, 22)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppColors.cardBackground))
    }

    private func categoryCard(_ category: AlertCategory) -> some View {
        VStack(spacing: 8) {
            // إذا الصورة موجودة في Assets نعرضها، وإلا الأيقونة البديلة
            if let data = category.photo, let photo = UIImage(data: data) {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 74, height: 74)
                    .clipShape(Circle())
                    .frame(height: 80)
            } else if UIImage(named: category.image) != nil {
                Image(category.image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 80)
            } else {
                Image(systemName: category.symbol)
                    .font(.system(size: 55))
                    .frame(height: 80)
            }

            Text(category.name)
                .font(.subheadline.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundColor(category.foreground)
        .frame(maxWidth: .infinity)
        .frame(height: 136)
        .background(RoundedRectangle(cornerRadius: 12).fill(category.background))
        .overlay {
            if selectedCategory == category.name {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(category.foreground, lineWidth: 3)
            }
        }
    }

    // البطاقة المختارة، أو nil إذا ما فيه
    private var chosenCategory: AlertCategory? {
        allCategories.first { $0.name == selectedCategory }
    }

    // MARK: - شكل التنبيه على الساعة
    private var watchPreview: some View {
        HStack(spacing: 0) {
            // زر الساعة الجانبي
            Capsule()
                .fill(.black)
                .frame(width: 8, height: 40)
                .offset(y: -30)

            VStack(spacing: 10) {
                if let category = chosenCategory {
                    // ضغطنا بطاقة: نعرض صورتها واسمها
                    if let data = category.photo, let photo = UIImage(data: data) {
                        Image(uiImage: photo)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 70, height: 70)
                            .clipShape(Circle())
                            .frame(height: 70)
                    } else if UIImage(named: category.image) != nil {
                        Image(category.image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 70)
                    } else {
                        Image(systemName: category.symbol)
                            .font(.system(size: 50))
                    }
                    Text(category.name)
                        .font(.subheadline.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
                    // وإلا نعرض الأيقونة المختارة من الصف
                    IconView(name: icon, size: 42)
                    Text(title)
                        .font(.subheadline.bold())
                }
            }
            .foregroundColor(iconColor)
            .frame(width: 122, height: 140)
            .background(RoundedRectangle(cornerRadius: 24).fill(color))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.black, lineWidth: 5))
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - زر الحفظ
    private var saveButton: some View {
        Button {
            // هنا كود الحفظ
        } label: {
            Label("حفظ", systemImage: "checkmark")
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 220, height: 44)
                .background(Capsule().fill(teal))
        }
    }
}

// يعرض الأيقونة، ومنها الحالات الخاصة
struct IconView: View {
    let name: String
    let size: CGFloat

    var body: some View {
        Group {
            if name == "door.tram" {
                HStack(alignment: .bottom, spacing: 1) {
                    Image(systemName: "door.left.hand.closed")
                    Image(systemName: "tram.fill")
                        .font(.system(size: size * 0.6))
                }
            } else {
                Image(systemName: name)
            }
        }
        .font(.system(size: size))
        .environment(\.layoutDirection, .leftToRight)
    }
}

// MARK: - البوب أب: تصنيف جديد
struct NewCategoryView: View {
    let existingNames: [String]
    let onSave: (String, Data) -> Void

    @Environment(\.dismiss) private var dismiss   // لإغلاق البوب أب
    @State private var name = ""
    @State private var photoData: Data? = nil
    @State private var pickedItem: PhotosPickerItem? = nil
    @State private var showPicker = false

    private let teal = AppColors.teal

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // ما يصير حفظ إلا باسم غير مكرر وصورة
    private var canSave: Bool {
        !trimmedName.isEmpty && !existingNames.contains(trimmedName) && photoData != nil
    }

    var body: some View {
        VStack(spacing: 18) {
            topBar
            photoButton
            nameField

            if existingNames.contains(trimmedName) {
                Text("هذا الاسم موجود")
                    .font(.caption)
                    .foregroundColor(.red)
            }

            Button(action: save) {
                Label("حفظ", systemImage: "checkmark")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 220, height: 44)
                    .background(Capsule().fill(teal))
            }
            .disabled(!canSave)
            .opacity(canSave ? 1 : 0.4)

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 28)
        .background(AppColors.background.ignoresSafeArea())
        .photosPicker(isPresented: $showPicker, selection: $pickedItem, matching: .images)
        .task(id: pickedItem) {
            // نحمل الصورة اللي اختارها المستخدم
            if let data = try? await pickedItem?.loadTransferable(type: Data.self) {
                photoData = data
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundColor(.black)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(AppColors.cardBackground))
                    .shadow(color: .black.opacity(0.08), radius: 8)
            }
            .accessibilityLabel("إغلاق")

            Spacer()
            Text("تصنيف جديد").font(.headline)
            Spacer()

            Button(action: save) {
                Image(systemName: "checkmark")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(teal))
            }
            .disabled(!canSave)
            .opacity(canSave ? 1 : 0.4)
            .accessibilityLabel("حفظ")
        }
    }

    private var photoButton: some View {
        Button {
            showPicker = true
        } label: {
            VStack(spacing: 10) {
                if let data = photoData, let photo = UIImage(data: data) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 110, height: 110)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                } else {
                    Image(systemName: "photo.badge.plus")
                        .font(.system(size: 70))
                        .foregroundColor(teal)
                }
                Text(photoData == nil ? "إضافة صورة" : "تغيير الصورة")
                    .font(.subheadline.bold())
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 180)
            .background(RoundedRectangle(cornerRadius: 14).fill(AppColors.cardBackground))
            .shadow(color: .black.opacity(0.06), radius: 8)
        }
    }

    private var nameField: some View {
        HStack(spacing: 12) {
            Text("الاسم").font(.subheadline.bold())
            TextField("مثال: الجد", text: $name)
        }
        .padding(.horizontal, 16)
        .frame(height: 46)
        .background(RoundedRectangle(cornerRadius: 14).fill(AppColors.cardBackground))
        .shadow(color: .black.opacity(0.06), radius: 8)
    }

    private func save() {
        guard canSave, let photoData else { return }
        onSave(trimmedName, photoData)
        dismiss()
    }
}

#Preview {
    AddSoundView()
}
