import SwiftUI
import PhotosUI

struct AddSoundView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = AddSoundViewModel()
    @State private var colorPage: Int? = 0
    @State private var photoItem: PhotosPickerItem?

    private let teal = AppColors.teal

    var body: some View {
        ScrollView {
            VStack(spacing: AppDesign.Spacing.large) {
                header
                AlertCategoriesView(viewModel: viewModel)

                // الخيار الثاني: كلمة جديدة
                if viewModel.isNew {
                    newWordCard
                }

                // بعد الاختيار تطلع الإعدادات
                if viewModel.selectedCategory != nil {
                    settingsCard
                    AlertBottomView(viewModel: viewModel)
                }
            }
            .padding(.horizontal, 26)
            .padding(.vertical, AppDesign.Spacing.small)
        }
        .scrollIndicators(.hidden)
        .background(AppColors.background.ignoresSafeArea())
        .environment(\.layoutDirection, .rightToLeft)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - العنوان (نفس صفحة التعديل)
    private var header: some View {
        ZStack {
            Text("إضافة تنبيه")
                .appFont(AppDesign.FontSize.medium, weight: .bold)
                .foregroundStyle(.black)

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: AppDesign.FontSize.medium, weight: .medium))
                        .foregroundStyle(AppColors.teal)
                        .frame(width: 44, height: 44)
                        .contentShape(Circle())
                        .glassEffect(.clear.interactive(), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("رجوع")

                Spacer()

                Button {
                    viewModel.playExplanation()
                } label: {
                    HStack(spacing: AppDesign.Spacing.medium) {
                        Image(systemName: "play.fill")
                            .font(.system(size: AppDesign.FontSize.regular))
                            .foregroundStyle(AppColors.teal)

                        Text("شرح")
                            .appFont(AppDesign.FontSize.small, weight: .semibold)
                            .foregroundStyle(.black)
                    }
                    .padding(.horizontal, 16)
                    .frame(minWidth: 88, minHeight: 44)
                    .contentShape(Capsule())
                    .glassEffect(.regular.interactive(), in: Capsule())
                }
            }
        }
    }

    // MARK: - كلمة جديدة: الكلمة والعنوان والصورة
    private var newWordCard: some View {
        VStack(spacing: 12) {
            inputField("الكلمة", icon: "ear.fill", text: $viewModel.word)
            inputField("العنوان", icon: "pencil.line", text: $viewModel.alertTitle)
            photoButton
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppColors.cardBackground))
    }

    // صورة اختيارية
    private var photoButton: some View {
        PhotosPicker(selection: $photoItem, matching: .images) {
            Group {
                if let data = viewModel.photo, let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "photo.badge.plus")
                        .font(.title2)
                        .foregroundStyle(teal)
                }
            }
            .frame(width: 64, height: 64)
            .background(AppColors.background)
            .clipShape(Circle())
        }
        .accessibilityLabel(viewModel.photo == nil ? "إضافة صورة" : "تغيير الصورة")
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                viewModel.photo = try? await item.loadTransferable(type: Data.self)
                photoItem = nil
            }
        }
    }

    private func inputField(_ placeholder: String, icon: String, text: Binding<String>) -> some View {
        HStack(spacing: 10) {
            TextField(placeholder, text: text)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.trailing)   // text on the right
                .submitLabel(.done)

            Image(systemName: icon)                  // last item = far right
                .font(.title3)
                .foregroundStyle(teal)
                .frame(width: 28)
                .accessibilityHidden(true)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(AppColors.background))
        .environment(\.layoutDirection, .leftToRight)   // fixed positions
    }

    // MARK: - الإعدادات
    private var settingsCard: some View {
        VStack(spacing: 14) {
            colorSection
            Divider()
            strengthSection
            Divider()
            patternSection
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppColors.cardBackground))
    }
    private func sectionTitle(_ title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(title)
                .font(.subheadline)
                .foregroundStyle(AppColors.primaryText)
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
            .foregroundStyle(.secondary)

            // وقت السحب: نبضة كل ما تتغير القوة درجة. لما يترك: يحس بالنمط كامل
            Slider(value: $viewModel.strength) { editing in
                if !editing { PatternHaptics.play(viewModel.selectedPattern, strength: viewModel.strength) }
            }
                .tint(teal)
                .accessibilityLabel("قوة الاهتزاز")
                .accessibilityValue(strengthWord(viewModel.strength))
                .onChange(of: Int(viewModel.strength * 10)) {
                    PatternHaptics.tick(strength: viewModel.strength)
                }
        }
    }

    private var patternSection: some View {
        VStack(spacing: 10) {
            sectionTitle("نمط الاهتزاز", icon: "water.waves")

            HStack(spacing: 0) {
                ForEach(EditOptions.patterns.indices, id: \.self) { index in
                    let isSelected = viewModel.selectedPattern == index

                    Button {
                        viewModel.selectedPattern = index
                        PatternHaptics.play(index, strength: viewModel.strength)
                    } label: {
                        WaveformIcon(heights: EditOptions.patterns[index])
                            .foregroundStyle(isSelected ? .white : .black)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(isSelected ? teal : .clear))
                            .selectionOutline(isSelected, in: Circle())
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("النمط \(index + 1)")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }

    private var colorSection: some View {
        VStack(spacing: 10) {
            sectionTitle("لون التنبيه", icon: "paintpalette.fill")

            pager(current: $colorPage) { page in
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
            viewModel.selectedColor = index
        } label: {
            Circle()
                .fill(AlertOptions.colors[index].background)
                .frame(width: 28, height: 28)
                .overlay {
                    if viewModel.selectedColor == index {
                        Circle().strokeBorder(teal, lineWidth: 2)
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(teal)
                    }
                }
                .frame(width: 44, height: 44)      // مساحة ضغط مريحة
                .contentShape(Rectangle())
        }
        .accessibilityLabel(AlertOptions.colors[index].name)
        .accessibilityAddTraits(viewModel.selectedColor == index ? .isSelected : [])
    }

    // MARK: - صفحتين تنسحب + النقاط
    private func pager<Content: View>(
        current: Binding<Int?>,
        @ViewBuilder content: @escaping (Int) -> Content
    ) -> some View {
        VStack(spacing: 8) {
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(0 ..< 2, id: \.self) { page in
                        content(page)
                            .containerRelativeFrame(.horizontal)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: current)
            .scrollIndicators(.hidden)
            .frame(height: 44)

            HStack(spacing: 5) {
                ForEach(0 ..< 2, id: \.self) { page in
                    Circle()
                        .fill(teal.opacity((current.wrappedValue ?? 0) == page ? 1 : 0.2))
                        .frame(width: 6, height: 6)
                        .onTapGesture {
                            withAnimation { current.wrappedValue = page }
                        }
                }
            }
            .accessibilityHidden(true)
        }
    }
}

#Preview {
    NavigationStack {
        AddSoundView()
    }
    .environment(\.layoutDirection, .rightToLeft)
}
