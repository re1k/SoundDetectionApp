// Target: iPhone only
import SwiftUI
import SwiftData

// MARK: - Edit Alert Screen

struct EditSoundView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    // Needed to turn a Color into something we can save
    @Environment(\.self) private var environment

    @State private var viewModel: EditSoundViewModel

    init(alert: SoundAlert) {
        _viewModel = State(initialValue: EditSoundViewModel(alert: alert))
    }

    // MARK: - THE EDIT PAGE
    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: AppDesign.Spacing.large) {
                    header
                    signLanguagePreview
                    settingsCard
                    watchPreview
                    saveButton
                }
                .padding(.horizontal, 26)
                .padding(.vertical, AppDesign.Spacing.small)
            }
            .scrollIndicators(.hidden)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .toolbar(.hidden, for: .navigationBar)
        .alert("تعذّر الحفظ", isPresented: $viewModel.showsSaveError) {
            Button("حسنًا", role: .cancel) { }
        }
    }
    
    // MARK: - Header
    private var header: some View {
        ZStack {
                Text("تعديل تنبيه")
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
    }
    
    
    // MARK: - Sign Language Video
    
    private var signLanguagePreview: some View {
        VStack(spacing: AppDesign.Spacing.medium) {
            Button {
                // TODO: play the sign language clip
            } label: {
                Image(systemName: "play.fill")
                    .font(.system(size: AppDesign.FontSize.title))
                    .foregroundStyle(AppColors.teal)
                    .frame(width: 45, height: 45)
                    .glassEffect(.regular.interactive(), in: Circle())
            }
            
            Text("مقطع لغة الإشارة")
                .font(.system(size: AppDesign.FontSize.small))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .background(
            AppColors.previewBackground,
            in: RoundedRectangle(cornerRadius: AppDesign.Radius.small)
        )
    }
    
    // MARK: - Settings Card
    
    private var settingsCard: some View {
        VStack(spacing: AppDesign.Spacing.small) {
            strengthSection
            Divider()
            patternSection
            Divider()
            colorSection
            Divider()
            iconSection
        }
        .padding(.horizontal, AppDesign.Spacing.medium)
        .padding(.vertical, AppDesign.Spacing.small)
        .background(
            AppColors.cardBackground,
            in: RoundedRectangle(cornerRadius: AppDesign.Radius.small)
        )
    }
    
    private func sectionTitle(_ title: String, icon: String) -> some View {
        HStack(spacing: AppDesign.Spacing.small) {
            Image(systemName: icon)
                .font(.system(size: AppDesign.FontSize.regular))
                .foregroundStyle(.black)
                .frame(width: 26)
            
            Text(title)
                .font(.system(size: AppDesign.FontSize.small))
                .foregroundStyle(AppColors.primaryText)
            
            Spacer()
        }
        .accessibilityAddTraits(.isHeader)
    }
    
    private var strengthSection: some View {
        VStack(spacing: 0) {
            sectionTitle("قوة الاهتزاز", icon: "applewatch.radiowaves.left.and.right")
                .padding(.bottom, AppDesign.Spacing.small)
            
            HStack {
                Text("ضعيف")
                Spacer()
                Text("قوي")
            }
            .font(.caption)
            .foregroundStyle(.tertiary)
            
            // In right-to-left layout the slider fills from the right.
            Slider(value: $viewModel.strength, in: 0...1)
                .tint(AppColors.teal)
                .accessibilityLabel("قوة الاهتزاز")
        }
    }
    
    private var patternSection: some View {
        VStack(spacing: AppDesign.Spacing.small) {
            sectionTitle("نمط الاهتزاز", icon: "water.waves")

            HStack(spacing: 0) {
                ForEach(0..<6, id: \.self) { index in
                    Button {
                        viewModel.selectedPattern = index
                        PatternHaptics.play(index, strength: viewModel.strength)
                    } label: {
                        WaveformIcon(heights: viewModel.patterns[index])
                            .foregroundStyle(viewModel.selectedPattern == index ? .white : .black)
                            .frame(width: 36, height: 36)
                            .background(
                                viewModel.selectedPattern == index ? AppColors.teal : .clear,
                                in: Circle()
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("النمط \(index + 1)")
                    .accessibilityAddTraits(viewModel.selectedPattern == index ? .isSelected : [])
                }
            }
        }
    }
    
    private var colorSection: some View {
        VStack(spacing: AppDesign.Spacing.small) {
            sectionTitle("لون التنبيه", icon: "paintpalette.fill")
            
            PagedOptions(count: viewModel.colors.count, perPage: 4) { index in
                Button {
                    viewModel.selectedColor = index
                } label: {
                    Circle()
                        .fill(viewModel.colors[index])
                        .frame(width: 26, height: 26)
                        .overlay {
                            if viewModel.selectedColor == index {
                                Circle().stroke(AppColors.teal, lineWidth: 2)
                                Image(systemName: "checkmark")
                                    .font(.system(size: AppDesign.FontSize.small))
                                    .foregroundStyle(AppColors.teal)
                            }
                        }
                        .frame(width: 36, height: 36)
                }
                .accessibilityLabel("اللون \(index + 1)")
                .accessibilityAddTraits(viewModel.selectedColor == index ? .isSelected : [])
            }
        }
    }
    
    private var iconSection: some View {
        VStack(spacing: AppDesign.Spacing.small) {
            sectionTitle("الأيقونة", icon: "photo.fill")
            
            PagedOptions(count: viewModel.icons.count, perPage: 5) { index in
                Button {
                    viewModel.selectedIcon = index
                } label: {
                    AlertIconView(icon: viewModel.icons[index])
                        .font(.system(size: AppDesign.FontSize.medium))
                        .foregroundStyle(viewModel.selectedIcon == index ? .white : .black)
                        .frame(width: 36, height: 36)
                        .background(
                            viewModel.selectedIcon == index ? AppColors.teal : .clear,
                            in: Circle()
                        )
                }
                .accessibilityLabel("الأيقونة \(index + 1)")
                .accessibilityAddTraits(viewModel.selectedIcon == index ? .isSelected : [])
            }
        }
    }
    
    // MARK: - Watch Preview
    
    private var watchPreview: some View {
        VStack(spacing: AppDesign.Spacing.medium) {
            AlertIconView(icon: viewModel.icons[viewModel.selectedIcon])
                .font(.system(size: 40))
                .foregroundStyle(viewModel.theme.iconColor)
            
            Text(viewModel.title)
                .font(.system(size: AppDesign.FontSize.small, weight: .bold))
        }
        .foregroundStyle(viewModel.theme.iconColor)
        .frame(width: 110, height: 128)
        .background(
            viewModel.watchColor,
            in: RoundedRectangle(cornerRadius: AppDesign.Radius.medium)
        )
        .overlay {
            RoundedRectangle(cornerRadius: AppDesign.Radius.medium)
                .stroke(.black, lineWidth: 5)
        }
        // Digital crown, on the physical right side of the watch.
        // "leading" is the right edge in right-to-left layout.
        .background(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 4)
                .fill(.black)
                .frame(width: 12, height: 38)
                .offset(x: -8, y: 12)
        }
        .accessibilityElement(children: .combine)
    }
    
    // MARK: - Save Button
    
    private var saveButton: some View {
        Button {
            if viewModel.save(context: context, environment: environment) {
                dismiss()
            }
        } label: {
            HStack(spacing: AppDesign.Spacing.small) {
                Image(systemName: "checkmark")
                Text("حفظ")
            }
            .font(.system(size: AppDesign.FontSize.regular, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 180, height: 30)
        }
        .buttonStyle(.glassProminent)
        .tint(AppColors.teal)
    }
}

// MARK: - Preview
#Preview {
    let container = try! ModelContainer(
        for: SoundAlert.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let alert = SoundAlert.defaults()[3]
    container.mainContext.insert(alert)

    return EditSoundView(alert: alert)
        .modelContainer(container)
}
