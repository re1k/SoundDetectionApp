// Target: iPhone only
import SwiftUI
import SwiftData
import AVKit

// MARK: - مقاسات الكرت
// العبي بالأرقام هنا وشوفي النتيجة في Preview.

enum CardLayout {
    static let cardRadius: CGFloat   = 20    // استدارة الكرت الأبيض
    static let cardPadding: CGFloat  = 10    // المسافة بين الكرت الأبيض والمستطيل الملون

    static let tileHeight: CGFloat   = 110    // ارتفاع المستطيل الملون
    static let tileRadius: CGFloat   = 13    // استدارة المستطيل الملون
    static let iconSize: CGFloat     = 40    // حجم الأيقونة

    static let playSize: CGFloat     = 24    // دائرة زر الفيديو
    static let playInset: CGFloat    = 7     // بعدها عن الزاوية

    static let nameSize: CGFloat     = AppDesign.FontSize.small   // حجم أسماء الكروت (15)
    static let rowPadding: CGFloat   = 12    // المسافة فوق وتحت سطر الاسم
    static let toggleScale: CGFloat  = 0.78  // حجم التوقل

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

    // MARK: فيديو لغة الإشارة

    /// المشغل: موجود لما المقطع شغال، وفاضي لما يكون متوقف
    @State private var player: AVPlayer?

    /// ملف المقطع: mp4 بنفس مفتاح التنبيه، مثل adhan.mp4
    private var videoURL: URL? {
        Bundle.main.url(forResource: alert.key, withExtension: "mp4")
    }

    private func playVideo() {
        guard let videoURL else { return }
        let newPlayer = AVPlayer(url: videoURL)
        newPlayer.isMuted = true
        withAnimation { player = newPlayer }
        newPlayer.play()
    }

    private func stopVideo() {
        player?.pause()
        withAnimation { player = nil }
    }

    var body: some View {
        VStack(spacing: 0) {

            // المستطيل الملون والأيقونة
            ZStack {
                RoundedRectangle(cornerRadius: CardLayout.tileRadius, style: .continuous)
                    .fill(alert.theme.background)

                if let player {
                    // المقطع يشتغل مكان الأيقونة
                    PlayerLayerView(player: player)
                        .clipShape(RoundedRectangle(cornerRadius: CardLayout.tileRadius, style: .continuous))
                        .transition(.opacity)
                } else {
                    AlertIconView(icon: alert.icon)
                        .font(.system(size: CardLayout.iconSize))
                        .foregroundStyle(AlertTheme.picked(alert.colorIndex, or: alert.theme).iconColor)
                        .transition(.opacity)
                }
            }
            .frame(height: CardLayout.tileHeight)

            // زر الفيديو في الزاوية
            .overlay(alignment: .bottomLeading) {
                Button {
                    if player == nil { playVideo() } else { stopVideo() }
                } label: {
                    Image(systemName: player == nil ? "play.fill" : "stop.fill")
                        .font(.system(size: CardLayout.playSize * 0.42, weight: .bold))
                        .foregroundStyle(AppColors.teal)
                        .frame(width: CardLayout.playSize, height: CardLayout.playSize)
                        .background(.white.opacity(0.75), in: Circle())
                        .padding(CardLayout.playInset)
                        .contentShape(Rectangle())   // مساحة ضغط أكبر من الدائرة
                }
                .buttonStyle(.plain)
                .disabled(videoURL == nil)          // ما فيه مقطع = الزر باهت
                .opacity(videoURL == nil ? 0.4 : 1)
                .accessibilityLabel(player == nil ? "تشغيل فيديو \(alert.name) بلغة الإشارة" : "إيقاف الفيديو")
            }

            // الاسم والتوقل
            HStack {
                Text(alert.name)
                    .font(.system(size: CardLayout.nameSize, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Toggle(alert.name, isOn: $alert.isOn)
                    .labelsHidden()
                    .tint(AppColors.teal)
                    .environment(\.layoutDirection, .leftToRight)
                    .scaleEffect(CardLayout.toggleScale)
                    .frame(width: 64 * CardLayout.toggleScale, height: 28 * CardLayout.toggleScale)
            }
            .padding(.horizontal, 4)
            .padding(.vertical, CardLayout.rowPadding)
        }
        .padding([.horizontal, .top], CardLayout.cardPadding)
        .background(AppColors.cardBackground,
                    in: RoundedRectangle(cornerRadius: CardLayout.cardRadius, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
        // لما يخلص المقطع ترجع الأيقونة
        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)) { note in
            if let item = note.object as? AVPlayerItem, item === player?.currentItem {
                stopVideo()
            }
        }
        // إذا راح المستخدم لصفحة ثانية، يوقف المقطع
        .onDisappear { stopVideo() }
        // In edit mode the whole card is one button
        .overlay {
            if isEditing {
                Button(action: onSelect) {
                    Color.clear.contentShape(Rectangle())
                }
                .accessibilityLabel("تعديل \(alert.name)")
            }
        }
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
