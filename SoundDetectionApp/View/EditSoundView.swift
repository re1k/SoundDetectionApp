// Target: iPhone only
import SwiftUI
import SwiftData
import AVKit
import PhotosUI

// MARK: - Edit Alert Screen

struct EditSoundView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    // Needed to turn a Color into something we can save
    @Environment(\.self) private var environment

    @State private var viewModel: EditSoundViewModel

    // صورة تنبيه المستخدم، وما تنحفظ إلا مع زر الحفظ
    private let alert: SoundAlert
    @State private var photoItem: PhotosPickerItem?
    @State private var newPhoto: Data?

    // MARK: فيديو لغة الإشارة
    private let videoKey: String            // مفتاح التنبيه، مثل adhan
    @State private var player: AVPlayer?    // ينجهز أول ما تفتح الصفحة
    @State private var isPlaying = false

    // MARK: الحذف (لتنبيهات المستخدم بس)
    /// الصفحة الرئيسية هي اللي تحذف، عشان تطلع شريط "تراجع"
    private let onDelete: (() -> Void)?
    @State private var isConfirmingDelete = false

    init(alert: SoundAlert, onDelete: (() -> Void)? = nil) {
        _viewModel = State(initialValue: EditSoundViewModel(alert: alert))
        videoKey = alert.key
        self.alert = alert
        self.onDelete = onDelete
    }

    /// نفس مقاطع الصفحة الرئيسية: adhan.mp4 وغيرها
    private var videoURL: URL? {
        SignVideo.url(for: videoKey)
    }

    /// يشتغل المقطع لحاله أول ما تفتح الصفحة
    private func startOnOpen() {
        guard player == nil, let videoURL else { return }
        let newPlayer = AVPlayer(url: videoURL)
        newPlayer.isMuted = true
        player = newPlayer
        // ما يشتغل لحاله إذا المستخدم موقف التشغيل التلقائي
        if UIAccessibility.isVideoAutoplayEnabled { playVideo() }
    }

    private func playVideo() {
        guard let player else { return }
        player.seek(to: .zero)
        player.play()
        withAnimation { isPlaying = true }
    }

    private func stopVideo() {
        player?.pause()
        withAnimation { isPlaying = false }
    }

    // MARK: - THE EDIT PAGE
    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: AppDesign.Spacing.large) {
                    header
                    // التنبيه الأساسي: مقطع لغة الإشارة
                    // تنبيه المستخدم: خانة لتعديل الاسم
                    if viewModel.canRename {
                        nameCard
                    if !viewModel.canSave {
                        Label("اكتب اسم التنبيه", systemImage: "exclamationmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                    } else {
                        signLanguagePreview
                    }
                    settingsCard
                    watchPreview
                    saveButton

                    // الحذف: آخر الصفحة ومفصول عن الحفظ، نفس "حذف جهة الاتصال" في iOS
                    if viewModel.canRename, onDelete != nil {
                        deleteButton
                    }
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
                    // TODO: play the explanation video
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
    
    
    // MARK: - Sign Language Video
    // يشتغل أول ما تفتح الصفحة، ولما يخلص يوقف ويصير شفاف وفوقه زر التشغيل

    private var signLanguagePreview: some View {
        ZStack {
            if let player {
                EditVideoLayerView(player: player)
                    .opacity(isPlaying ? 1 : EditVideoLayout.pausedOpacity)
            }

            // زر التشغيل يطلع لما يكون المقطع واقف
            if !isPlaying {
                VStack(spacing: AppDesign.Spacing.small) {
                    Image(systemName: "play.fill")
                        .font(.system(size: AppDesign.FontSize.title))
                        .foregroundStyle(AppColors.teal)
                        .frame(width: 50, height: 50)
                        .glassEffect(.regular.interactive(), in: Circle())

                    Text("شاهد مرة أخرى")
                        .appFont(AppDesign.FontSize.small, weight: .semibold)
                        .foregroundStyle(AppColors.primaryText)
                }
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: EditVideoLayout.playingHeight)
        .background(
            AppColors.previewBackground,
            in: RoundedRectangle(cornerRadius: AppDesign.Radius.small)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppDesign.Radius.small))
        .contentShape(RoundedRectangle(cornerRadius: AppDesign.Radius.small))
        // الضغط على المستطيل: يشغل إذا واقف، ويوقف إذا شغال
        .onTapGesture {
            if isPlaying { stopVideo() } else { playVideo() }
        }
        .accessibilityElement()
        .accessibilityLabel(isPlaying ? "إيقاف مقطع لغة الإشارة" : "تشغيل مقطع لغة الإشارة")
        .accessibilityAddTraits(.isButton)
        .onAppear { startOnOpen() }
        // لما يخلص المقطع يوقف ويصير شفاف
        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)) { note in
            if let item = note.object as? AVPlayerItem, item === player?.currentItem {
                stopVideo()
            }
        }
        .onDisappear { stopVideo() }
    }
    
    // MARK: - اسم التنبيه (لتنبيهات المستخدم بس)

    private var nameCard: some View {
        HStack(spacing: 10) {
            TextField("الاسم", text: $viewModel.name)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.trailing)
                .submitLabel(.done)
                .accessibilityLabel("اسم التنبيه")

            Image(systemName: "pencil.line")
                .font(.title3)
                .foregroundStyle(AppColors.teal)
                .frame(width: 28)
                .accessibilityHidden(true)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(AppColors.cardBackground))
        // إطار أحمر إذا الاسم فاضي
        .overlay {
            if !viewModel.canSave {
                RoundedRectangle(cornerRadius: 12).stroke(.red, lineWidth: 2)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    // MARK: - صورة التنبيه (بدل الأيقونات لتنبيهات المستخدم)

    private var photoSection: some View {
        PhotosPicker(selection: $photoItem, matching: .images) {
            AlertTilePicture(photo: newPhoto ?? alert.photo,
                             imageName: alert.imageName,
                             icon: alert.icon,
                             size: 72)
                .foregroundStyle(AppColors.teal)
                .frame(width: 72, height: 72)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "camera.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white, AppColors.teal)
                }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppDesign.Spacing.small)
        .accessibilityLabel("تغيير الصورة")
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    newPhoto = smallPhoto(data)
                }
                photoItem = nil
            }
        }
    }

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

    // MARK: - Settings Card
    
    private var settingsCard: some View {
        VStack(spacing: AppDesign.Spacing.small) {
            strengthSection
            Divider()
            patternSection
            Divider()
            colorSection
            Divider()
            // تنبيه المستخدم يغير صورته، والأساسي يختار أيقونة
            if viewModel.canRename {
                photoSection
            } else {
                iconSection
            }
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
                .appFont(AppDesign.FontSize.small)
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
            .foregroundStyle(.secondary)
            
            // In right-to-left layout the slider fills from the right.
            // وقت السحب: نبضة كل ما تتغير القوة درجة. لما يترك: يحس بالنمط كامل
            Slider(value: $viewModel.strength, in: 0...1) { editing in
                if !editing { PatternHaptics.play(viewModel.selectedPattern, strength: viewModel.strength) }
            }
                .tint(AppColors.teal)
                .accessibilityLabel("قوة الاهتزاز")
                .accessibilityValue(strengthWord(viewModel.strength))
                .onChange(of: Int(viewModel.strength * 10)) {
                    PatternHaptics.tick(strength: viewModel.strength)
                }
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
                            .selectionOutline(viewModel.selectedPattern == index, in: Circle())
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
                .accessibilityLabel(alertColorName(index))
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
                        .font(.system(size: 18))              // حجم الأيقونات في قسم "الأيقونة"
                        .foregroundStyle(viewModel.selectedIcon == index ? .white : .black)
                        .frame(width: 44, height: 44)         // دائرة أكبر شوي، ومساحة ضغط مريحة
                        .background(
                            viewModel.selectedIcon == index ? AppColors.teal : .clear,
                            in: Circle()
                        )
                        .selectionOutline(viewModel.selectedIcon == index, in: Circle())
                }
                .accessibilityLabel("الأيقونة \(index + 1)")
                .accessibilityAddTraits(viewModel.selectedIcon == index ? .isSelected : [])
            }
        }
    }
    
    // MARK: - Watch Preview
    
    private var watchPreview: some View {
        VStack(spacing: AppDesign.Spacing.medium) {
            if viewModel.canRename {
                AlertTilePicture(photo: newPhoto ?? alert.photo,
                                 imageName: alert.imageName,
                                 icon: alert.icon,
                                 size: 60)
            } else {
                AlertIconView(icon: viewModel.icons[viewModel.selectedIcon])
                    .font(.system(size: 40))
            }
            
            Text(viewModel.title)
                .appFont(AppDesign.FontSize.small, weight: .bold)
        }
        .foregroundStyle(viewModel.theme.iconColor)
        .frame(width: 110, height: 128)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)   // معاينة بحجم الساعة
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
            if let newPhoto { alert.photo = newPhoto }   // قبل الحفظ
            if viewModel.save(context: context, environment: environment) {
                announce("تم الحفظ")
                dismiss()
            }
        } label: {
            HStack(spacing: AppDesign.Spacing.small) {
                Image(systemName: "checkmark")
                Text("حفظ")
            }
            .font(.system(size: AppDesign.FontSize.regular, weight: .semibold))
            .foregroundStyle(.white)
            .frame(minWidth: 180, minHeight: 30)
        }
        .buttonStyle(.glassProminent)
        .tint(AppColors.teal)
        .disabled(!viewModel.canSave)   // ما ينحفظ تنبيه بدون اسم
    }
}

// MARK: - زر الحذف (أسلوب iOS: سطر أحمر آخر الصفحة، ويطلب تأكيد)

extension EditSoundView {
    var deleteButton: some View {
        Button(role: .destructive) {
            isConfirmingDelete = true
        } label: {
            Label("حذف التنبيه", systemImage: "trash")
                .appFont(AppDesign.FontSize.regular)
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(AppColors.cardBackground,
                            in: RoundedRectangle(cornerRadius: AppDesign.Radius.small))
                .contentShape(RoundedRectangle(cornerRadius: AppDesign.Radius.small))
        }
        .buttonStyle(.plain)
        .confirmationDialog("حذف \(viewModel.title)؟",
                            isPresented: $isConfirmingDelete,
                            titleVisibility: .visible) {
            Button("حذف التنبيه", role: .destructive) {
                dismiss()        // نرجع للرئيسية
                onDelete?()      // وهي تحذف وتطلع شريط "تراجع"
            }
            Button("إلغاء", role: .cancel) { }
        } message: {
            Text("ما راح يوصلك هذا التنبيه بعد الحين.")
        }
    }
}

// MARK: - مقاس الفيديو في صفحة التعديل

enum EditVideoLayout {
    static let playingHeight: CGFloat = 198   // ارتفاع مستطيل المقطع
    static let pausedOpacity: Double = 0.35   // شفافية المقطع لما يكون واقف
}

// MARK: - عرض الفيديو في صفحة التعديل

private struct EditVideoLayerView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> EditVideoUIView {
        let view = EditVideoUIView()
        view.playerLayer.videoGravity = .resizeAspect   // يبين المقطع كامل
        view.playerLayer.player = player
        return view
    }

    func updateUIView(_ uiView: EditVideoUIView, context: Context) {
        uiView.playerLayer.player = player
    }
}

private final class EditVideoUIView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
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
