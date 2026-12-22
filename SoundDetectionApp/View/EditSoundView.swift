import SwiftUI

// MARK: - Models
enum AlertIcon: Hashable {
    case symbol(String)
    case trainDoor
}

// MARK: - Edit Alert Screen

struct EditSoundView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var strength: Double = 0.63
    @State private var selectedPattern = 0
    @State private var selectedColor = 3
    @State private var selectedIcon = 0
    
    private let alertTitle = "شخص يناديك"
    
    // Listed right to left, as they appear on screen.
    private let patterns: [[CGFloat]] = [
        // Page 1
        [7, 14, 22, 16, 10],
        [3, 6, 10, 6, 3],
        [6, 14, 18, 10, 6],
        [8, 16, 22, 16, 8],
        [6, 10, 18, 14, 6],
        [3, 6, 10, 6, 3],
        // Page 2 (placeholders)
        [18, 8, 18, 8, 18],
        [4, 10, 16, 20, 22],
        [22, 20, 16, 10, 4]
    ]
    
    private let colors: [Color] =
    Array(AppColors.watchColors.reversed()) + [
        // Page 2 (placeholders)
        Color(hex: "FFF0A8"),
        Color(hex: "FFC1D6")
    ]
    
    private let icons: [AlertIcon] = [
        // Page 1
        .symbol("questionmark.square"),
        .symbol("airplane.departure"),
        .symbol("airplane.arrival"),
        .trainDoor,
        .symbol("shippingbox.fill"),
        // Page 2 (placeholders)
        .symbol("bell.fill"),
        .symbol("car.fill"),
        .symbol("house.fill")
    ]
    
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
            Slider(value: $strength, in: 0...1)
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
                        selectedPattern = index
                    } label: {
                        WaveformIcon(heights: patterns[index])
                            .foregroundStyle(selectedPattern == index ? .white : .black)
                            .frame(width: 36, height: 36)
                            .background(
                                selectedPattern == index ? AppColors.teal : .clear,
                                in: Circle()
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("النمط \(index + 1)")
                    .accessibilityAddTraits(selectedPattern == index ? .isSelected : [])
                }
            }
        }
    }
    
    private var colorSection: some View {
        VStack(spacing: AppDesign.Spacing.small) {
            sectionTitle("لون التنبيه", icon: "paintpalette.fill")
            
            PagedOptions(count: colors.count, perPage: 4) { index in
                Button {
                    selectedColor = index
                } label: {
                    Circle()
                        .fill(colors[index])
                        .frame(width: 26, height: 26)
                        .overlay {
                            if selectedColor == index {
                                Circle().stroke(AppColors.teal, lineWidth: 2)
                                Image(systemName: "checkmark")
                                    .font(.system(size: AppDesign.FontSize.small))
                                    .foregroundStyle(AppColors.teal)
                            }
                        }
                        .frame(width: 36, height: 36)
                }
                .accessibilityLabel("اللون \(index + 1)")
                .accessibilityAddTraits(selectedColor == index ? .isSelected : [])
            }
        }
    }
    
    private var iconSection: some View {
        VStack(spacing: AppDesign.Spacing.small) {
            sectionTitle("الأيقونة", icon: "photo.fill")
            
            PagedOptions(count: icons.count, perPage: 5) { index in
                Button {
                    selectedIcon = index
                } label: {
                    AlertIconView(icon: icons[index])
                        .font(.system(size: AppDesign.FontSize.medium))
                        .foregroundStyle(selectedIcon == index ? .white : .black)
                        .frame(width: 36, height: 36)
                        .background(
                            selectedIcon == index ? AppColors.teal : .clear,
                            in: Circle()
                        )
                }
                .accessibilityLabel("الأيقونة \(index + 1)")
                .accessibilityAddTraits(selectedIcon == index ? .isSelected : [])
            }
        }
    }
    
    // MARK: - Watch Preview
    
    private var watchPreview: some View {
        VStack(spacing: AppDesign.Spacing.medium) {
            AlertIconView(icon: icons[selectedIcon])
                .font(.system(size: 40))
            
            Text(alertTitle)
                .font(.system(size: AppDesign.FontSize.small, weight: .bold))
        }
        .foregroundStyle(AppColors.watchText)
        .frame(width: 110, height: 128)
        .background(
            colors[selectedColor],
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
            // TODO: save the alert settings
            dismiss()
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

// MARK: - Paged Options Row

/// A horizontally paged row of options with page dots.
private struct PagedOptions<Content: View>: View {

    let count: Int
    let perPage: Int
    @ViewBuilder let content: (Int) -> Content

    @State private var page: Int? = 0

    private var pageCount: Int {
        (count + perPage - 1) / perPage
    }

    var body: some View {
        VStack(spacing: 6) {
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(0..<pageCount, id: \.self) { pageIndex in
                        HStack(spacing: 0) {
                            ForEach(0..<perPage, id: \.self) { slot in
                                let index = pageIndex * perPage + slot

                                Group {
                                    if index < count {
                                        content(index)
                                    } else {
                                        Color.clear.frame(width: 36, height: 36)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .containerRelativeFrame(.horizontal)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $page)
            .scrollIndicators(.hidden)
            .frame(height: 40)

            HStack(spacing: 7) {
                ForEach(0..<pageCount, id: \.self) { index in
                    Circle()
                        .fill(index == (page ?? 0) ? AppColors.teal : AppColors.lightTeal)
                        .frame(width: 5, height: 5)
                }
            }
            .accessibilityHidden(true)
        }
    }
}

// MARK: - Waveform Icon
private struct WaveformIcon: View {

    let heights: [CGFloat]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(heights.indices, id: \.self) { index in
                Capsule()
                    .frame(width: 2, height: heights[index])
            }
        }
    }
}

// MARK: - Alert Icon
private struct AlertIconView: View {

    let icon: AlertIcon

    var body: some View {
        Group {
            switch icon {
            case .symbol(let name):
                Image(systemName: name)

            case .trainDoor:
                HStack(alignment: .bottom, spacing: 1) {
                    Image(systemName: "door.left.hand.closed")
                    Image(systemName: "tram.fill")
                        .scaleEffect(0.65, anchor: .bottom)
                }
            }
        }
        // Keep the artwork from being mirrored.
        .environment(\.layoutDirection, .leftToRight)
    }
}

// MARK: - Preview
#Preview {
    EditSoundView()
}
