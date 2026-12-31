// Target: iPhone only
import SwiftUI
import SwiftData
import AVKit

// MARK: - مقاسات الكرت
// العبي بالأرقام هنا وشوفي النتيجة في Preview.

enum CardLayout {
    static let cardRadius: CGFloat   = 20    // استدارة الكرت الأبيض
    static let cardPadding: CGFloat  = 10    // المسافة بين حواف الكرت والمحتوى
    static let innerSpacing: CGFloat = 8     // المسافة بين العنوان والمقطع والسطر اللي تحت

    static let titleSize: CGFloat    = AppDesign.FontSize.regular   // حجم اسم التنبيه فوق (18)

    static let videoHeight: CGFloat  = 90    // ارتفاع مستطيل المقطع
    static let videoRadius: CGFloat  = 13    // استدارة مستطيل المقطع
    static let playSize: CGFloat     = 34    // دائرة زر التشغيل في النص

    static let iconTileHeight: CGFloat = 38  // ارتفاع مستطيل الأيقونة الملون تحت
    static let tileRadius: CGFloat   = 10    // استدارة مستطيل الأيقونة
    static let iconSize: CGFloat     = 20    // حجم الأيقونة

    static let toggleScale: CGFloat  = 0.78  // حجم التوقل

    // المنطقة الآمنة حول التوقل (ما تفتح الإعدادات)
    static let toggleSafeWidth: CGFloat  = 90   // عرضها من يسار الكرت
    static let toggleSafeHeight: CGFloat = 80   // ارتفاعها من تحت الكرت
    static let stateSize: CGFloat    = 11    // حجم كلمة "مفعّل / متوقف" فوق التوقل

    // شكل التنبيه المتوقف
    static let offSaturation: Double = 0     // 0 = رمادي كامل، 1 = ألوان طبيعية
    static let offOpacity: Double    = 0.7   // كل ما صغر الرقم صار أبهت

    // قيم قديمة، خليناها عشان ما يخرب أي ملف ثاني يستخدمها
    static let tileHeight: CGFloat   = 110
    static let playInset: CGFloat    = 7
    static let nameSize: CGFloat     = AppDesign.FontSize.small
    static let rowPadding: CGFloat   = 12

    static let gridSpacing: CGFloat  = AppDesign.Spacing.medium   // بين الكروت (15)
}

// MARK: - ألوان الكرت

extension AlertTheme {
    var background: Color {
        switch self {
        case .yellow: AppColors.yellow
        case .green:  AppColors.green
        case .purple: AppColors.purple
        case .blue:   AppColors.blue
        case .orange: AppColors.orange
        case .red:    AppColors.red
        case .gray:   AppColors.gray
        }
    }

    var iconColor: Color {
        switch self {
        case .yellow: AppColors.yellowIcon
        case .green:  AppColors.greenIcon
        case .purple: AppColors.purpleIcon
        case .blue:   AppColors.blueIcon
        case .orange: AppColors.orangeIcon
        case .red:    AppColors.redIcon
        case .gray:   AppColors.grayIcon
        }
    }
}

extension AlertTheme {
    // Same order as the color circles
    static func picked(_ index: Int, or current: AlertTheme) -> AlertTheme {
        let all: [AlertTheme] = [.yellow, .green, .purple, .blue, .orange, .red, .gray]
        return all.indices.contains(index) ? all[index] : current
    }
}

// MARK: - كرت التنبيه

struct AlertCard: View {
    @Bindable var alert: SoundAlert   // the toggle is saved by SwiftData
    let isEditing: Bool
    let onSelect: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    // MARK: فيديو لغة الإشارة

    /// المشغل: ينجهز أول ما يطلع الكرت، عشان تبان أول لقطة من المقطع على طول
    @State private var player: AVPlayer?
    @State private var isPlaying = false

    /// ملف المقطع: mp4 بنفس مفتاح التنبيه، مثل adhan.mp4
    private var videoURL: URL? {
        SignVideo.url(for: alert.key)
    }

    /// لون الكرت: اللون اللي اختاره المستخدم في صفحة التعديل، وإذا ما اختار شي يبقى لونه الأصلي
    private var tileColor: Color {
        EditOptions.colors.indices.contains(alert.colorIndex)
            ? EditOptions.colors[alert.colorIndex]
            : alert.theme.background
    }

    /// التنبيه المتوقف يصير رمادي وباهت، والمفعّل بألوانه الطبيعية
    private var offLook: (saturation: Double, opacity: Double) {
        alert.isOn ? (1, 1) : (CardLayout.offSaturation, CardLayout.offOpacity)
    }

    private func preparePlayer() {
        guard player == nil, let videoURL else { return }
        let newPlayer = AVPlayer(url: videoURL)
        newPlayer.isMuted = true
        player = newPlayer
    }

    private func togglePlay() {
        guard let player else { return }
        if isPlaying {
            player.pause()
            player.seek(to: .zero)
            isPlaying = false
        } else {
            player.seek(to: .zero)
            player.play()
            isPlaying = true
        }
    }

    var body: some View {
        cardContent
    }

    private var cardContent: some View {
        VStack(spacing: CardLayout.innerSpacing) {

            // ١. اسم التنبيه فوق
            Text(alert.name)
                .appFont(CardLayout.titleSize, weight: .bold)
                .foregroundStyle(AppColors.title)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
                .opacity(offLook.opacity)


            // ٢. مستطيل المقطع، يطلع بس للتنبيه اللي له مقطع
            if videoURL != nil {
                videoArea
                    .saturation(offLook.saturation)
                    .opacity(offLook.opacity)
            }

            // ٣. تحت: مستطيل الأيقونة الملون والتوقل
            HStack(spacing: CardLayout.innerSpacing) {
                // الضغط على مستطيل الأيقونة يفتح إعدادات التنبيه مباشرة
                Button(action: onSelect) {
                    ZStack {
                        RoundedRectangle(cornerRadius: CardLayout.tileRadius, style: .continuous)
                            .fill(tileColor)

                        AlertTilePicture(photo: alert.photo,
                                         imageName: alert.imageName,
                                         icon: alert.icon)
                            .foregroundStyle(AlertTheme.picked(alert.colorIndex, or: alert.theme).iconColor)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: CardLayout.iconTileHeight)
                    .contentShape(RoundedRectangle(cornerRadius: CardLayout.tileRadius, style: .continuous))
                }
                .buttonStyle(.plain)
                .saturation(offLook.saturation)
                .opacity(offLook.opacity)
                .accessibilityLabel("إعدادات \(alert.name)")

                // التوقل وفوقه كلمة توضح حالته
                VStack(spacing: 2) {
                    Text(alert.isOn ? "مفعّل" : "متوقف")
                        .appFont(CardLayout.stateSize, weight: .semibold)
                        .foregroundStyle(alert.isOn ? AppColors.teal : .secondary)
                        .accessibilityHidden(true)   // التوقل نفسه يقرأ حالته

                    Toggle(alert.name, isOn: $alert.isOn)
                        .labelsHidden()
                        .tint(AppColors.teal)
                        .environment(\.layoutDirection, .leftToRight)
                        .scaleEffect(CardLayout.toggleScale)
                        .frame(width: 64 * CardLayout.toggleScale, height: 28 * CardLayout.toggleScale)
                }
                .opacity(isEditing ? 0.35 : 1)   // وقت التعديل: التوقل باهت لأنه مو المقصود
                .frame(maxWidth: .infinity, minHeight: CardLayout.iconTileHeight, alignment: .trailing)
                // منطقة آمنة حول التوقل: الضغط فيها ما يفتح الإعدادات
                .contentShape(Rectangle())
                .onTapGesture { }
            }
        }
        .padding(CardLayout.cardPadding)
        // منطقة آمنة حول التوقل (تحت يسار): الضغط فيها ما يفتح الإعدادات
        // كبري أو صغري المنطقة من CardLayout.toggleSafeWidth و toggleSafeHeight
        .background(alignment: .bottomTrailing) {
            Color.clear
                .frame(width: CardLayout.toggleSafeWidth, height: CardLayout.toggleSafeHeight)
                .contentShape(Rectangle())
                .onTapGesture { }
        }
        .background(AppColors.cardBackground,
                    in: RoundedRectangle(cornerRadius: CardLayout.cardRadius, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
        // الضغط على أي مكان في الكرت يفتح الإعدادات
        // ما عدا: التوقل وما حوله، ومستطيل المقطع (يشغل المقطع)
        .contentShape(RoundedRectangle(cornerRadius: CardLayout.cardRadius, style: .continuous))
        .onTapGesture(perform: onSelect)
        .animation(.easeInOut(duration: 0.25), value: alert.isOn)   // التحول بين المفعّل والمتوقف ناعم
        .onAppear { preparePlayer() }
        // لما يخلص المقطع يرجع لأول لقطة ويطلع زر التشغيل
        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)) { note in
            if let item = note.object as? AVPlayerItem, item === player?.currentItem {
                player?.seek(to: .zero)
                isPlaying = false
            }
        }
        // إذا راح المستخدم لصفحة ثانية، يوقف المقطع
        .onDisappear {
            player?.pause()
            isPlaying = false
        }
        // وضع التعديل: إطار بلون التطبيق + دائرة قلم في الزاوية
        // عشان يفهم المستخدم إنه يضغط على الكرت ويروح لإعداداته
        .overlay {
            if isEditing {
                RoundedRectangle(cornerRadius: CardLayout.cardRadius, style: .continuous)
                    .strokeBorder(AppColors.teal, lineWidth: 2)
                    .transition(.opacity)
            }
        }
        .overlay(alignment: .topTrailing) {
            if isEditing {
                Image(systemName: "pencil")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 26, height: 26)
                    .background(AppColors.teal, in: Circle())
                    .offset(x: -8, y: -8)
                    .transition(.scale.combined(with: .opacity))
                    .accessibilityHidden(true)
            }
        }
        // In edit mode the whole card is one button
        .overlay {
            if isEditing {
                Button(action: onSelect) {
                    Color.clear.contentShape(Rectangle())
                }
                .accessibilityLabel("تعديل \(alert.name)")
                .accessibilityHint("يفتح إعدادات التنبيه")
            }
        }

    }

    // MARK: مستطيل المقطع

    private var videoArea: some View {
        ZStack {
            // خلفية فاتحة من لون التنبيه
            RoundedRectangle(cornerRadius: CardLayout.videoRadius, style: .continuous)
                .fill(tileColor.opacity(0.3))

            if let player {
                PlayerLayerView(player: player)
            }

            // زر التشغيل في النص، يختفي وقت التشغيل
            if !isPlaying {
                Image(systemName: "play.fill")
                    .font(.system(size: CardLayout.playSize * 0.4, weight: .bold))
                    .foregroundStyle(AppColors.teal)
                    .frame(width: CardLayout.playSize, height: CardLayout.playSize)
                    .background(.white.opacity(0.85), in: Circle())
                    .opacity(videoURL == nil ? 0.4 : 1)   // ما فيه مقطع = الزر باهت
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: CardLayout.videoHeight)
        .clipShape(RoundedRectangle(cornerRadius: CardLayout.videoRadius, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: CardLayout.videoRadius, style: .continuous))
        // الضغط على المستطيل كله يشغل أو يوقف
        .onTapGesture {
            withAnimation { togglePlay() }
        }
        .accessibilityElement()
        .accessibilityLabel(isPlaying ? "إيقاف فيديو \(alert.name)" : "تشغيل فيديو \(alert.name) بلغة الإشارة")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - مكان مقاطع لغة الإشارة
// التنبيه له مقطع إذا فيه ملف mp4 بنفس مفتاحه، مثل adhan.mp4

enum SignVideo {
    static func url(for key: String) -> URL? {
        Bundle.main.url(forResource: key, withExtension: "mp4")
    }

    static func exists(for key: String) -> Bool {
        url(for: key) != nil
    }
}

// MARK: - عرض الفيديو داخل الكرت
// يعرض المقطع بدون أزرار تحكم.

private struct PlayerLayerView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> PlayerUIView {
        let view = PlayerUIView()
        view.playerLayer.videoGravity = .resizeAspectFill
        view.playerLayer.player = player
        return view
    }

    func updateUIView(_ uiView: PlayerUIView, context: Context) {
        uiView.playerLayer.player = player
    }
}

private final class PlayerUIView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
}

// صورة المستخدم، أو صورة Assets، أو أيقونة الكلمة، أو الأيقونة العادية
struct AlertTilePicture: View {
    let photo: Data?
    let imageName: String?
    let icon: AlertIcon
    var size: CGFloat = 34

    // نفس رموز البطاقات في صفحة الإضافة
    private let wordSymbols = [
        "word_mama": "figure.stand.dress",
        "word_baba": "figure.stand",
        "word_watchout": "exclamationmark.octagon.fill",
        "word_come": "hand.wave.fill",
        "word_help": "figure.fall",
        "questionmark": "questionmark",
        "email": "envelope.fill"            // أيقونة الرسالة لتنبيه "إيميل جديد"
    ]

    // الكلام اللي يقرأه VoiceOver لكل أيقونة
    private let wordLabels = [
        "word_mama": "ماما",
        "word_baba": "بابا",
        "word_watchout": "انتبه",
        "word_come": "تعال",
        "word_help": "مساعدة",
        "questionmark": "علامة استفهام",
        "email": "رسالة"
    ]

    private var spokenLabel: String {
        if let photo, UIImage(data: photo) != nil { return "صورة من اختيارك" }
        if let imageName {
            if UIImage(named: imageName) != nil {
                return wordLabels[imageName] ?? "صورة التنبيه"
            }
            if let word = wordLabels[imageName] { return word }
        }
        return icon.spokenName
    }
    var body: some View {
        picture
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spokenLabel)
            .accessibilityAddTraits(.isImage)
    }

    @ViewBuilder private var picture: some View {
        if let photo, let image = UIImage(data: photo) {
            let side = size <= 34 ? size * 0.75 : size

            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: side, height: side)
                .clipShape(Circle())
        } else if let imageName, UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(height: size)
        } else if let symbol = wordSymbols[imageName ?? ""] {
            Image(systemName: symbol)
                .font(.system(size: size * 0.6, weight: .bold))
        } else {
            AlertIconView(icon: icon)
                .font(.system(size: size * 0.6))
        }
    }
}

