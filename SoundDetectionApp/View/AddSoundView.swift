import SwiftUI

struct AddSoundView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = AddSoundViewModel()
    @State private var colorPage: Int? = 0
    @State private var iconPage: Int? = 0

    private let teal = AppColors.teal

    var body: some View {
        ScrollView {
            VStack(spacing: AppDesign.Spacing.large) {
                header
                modePicker

                if viewModel.mode == .sound {
                    recorderCard
                } else {
                    nameCard
                }

                settingsCard
                AlertBottomView(viewModel: viewModel)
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
                .font(.system(size: AppDesign.FontSize.medium, weight: .bold))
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
                            .font(.system(size: AppDesign.FontSize.small, weight: .semibold))
                            .foregroundStyle(.black)
                    }
                    .frame(width: 88, height: 40)
                    .contentShape(Capsule())
                    .glassEffect(.regular.interactive(), in: Capsule())
                }
            }
        }
    }

    // MARK: - صوت أو اسم
    private var modePicker: some View {
        Picker("نوع التنبيه", selection: $viewModel.mode) {
            Text("صوت").tag(AddSoundViewModel.Mode.sound)
            Text("اسمي").tag(AddSoundViewModel.Mode.name)
        }
        .pickerStyle(.segmented)
    }

    // MARK: - الاسم
    private var nameCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("اسمك", icon: "person.fill")

            TextField("اكتب اسمك بالعربي", text: $viewModel.userName)
                .textFieldStyle(.plain)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(AppColors.cardBackground))

            HStack {
                TextField("لقب (مثل: أبو فهد)", text: $viewModel.newNickname)
                    .textFieldStyle(.plain)
                    .submitLabel(.done)
                    .onSubmit { viewModel.addNickname() }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(AppColors.cardBackground))

                Button {
                    viewModel.addNickname()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(teal)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("إضافة لقب")
            }

            if !viewModel.nicknames.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.nicknames, id: \.self) { nickname in
                            Button {
                                viewModel.removeNickname(nickname)
                            } label: {
                                HStack(spacing: 6) {
                                    Text(nickname)
                                    Image(systemName: "xmark")
                                        .font(.caption2)
                                }
                                .font(.subheadline)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(teal))
                            }
                            .accessibilityLabel("حذف \(nickname)")
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppColors.surface))
    }

    // MARK: - التسجيل
    private var recorderCard: some View {
        VStack(spacing: 8) {
            waveform

            GlassEffectContainer(spacing: 10) {
                HStack(spacing: 14) {
                    smallButton("play.fill", label: "تشغيل", action: { viewModel.playRecording() })

                    Button {
                        viewModel.startRecording()
                    } label: {
                        Circle()
                            .fill(Color(red: 0.72, green: 0.22, blue: 0.19))
                            .frame(width: 30, height: 30)
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .accessibilityLabel("تسجيل")

                    smallButton("arrow.clockwise", label: "إعادة", action: { viewModel.resetRecording() })
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppColors.surface))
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

    private func smallButton(_ icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(teal)
                .frame(width: 22, height: 22)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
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
            .foregroundStyle(.gray)

            Slider(value: $viewModel.strength)
                .tint(teal)
                .accessibilityLabel("قوة الاهتزاز")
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
        }
        .accessibilityLabel(AlertOptions.colors[index].name)
    }

    // MARK: - الأيقونات
    private var iconSection: some View {
        VStack(spacing: 10) {
            sectionTitle("الأيقونة", icon: "photo")

            pager(current: $iconPage) { page in
                HStack {
                    // الصفحة الأولى من 0 إلى 4، والثانية من 5 إلى 8
                    ForEach(page == 0 ? 0 ..< 5 : 5 ..< AlertIcon.all.count, id: \.self) { index in
                        iconButton(index)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private func iconButton(_ index: Int) -> some View {
        let isSelected = viewModel.selectedIcon == index

        return Button {
            viewModel.selectIcon(index)
        } label: {
            AlertIconView(icon: AlertIcon.all[index])
                .font(.system(size: 19))
                .foregroundStyle(isSelected ? .white : .black)
                .frame(width: 40, height: 40)
                .background(Circle().fill(isSelected ? teal : .clear))
        }
        .accessibilityLabel("الأيقونة \(index + 1)")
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
        }
    }
}

#Preview {
    NavigationStack {
        AddSoundView()
    }
    .environment(\.layoutDirection, .rightToLeft)
}
