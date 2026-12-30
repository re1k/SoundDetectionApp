import SwiftUI

// MARK: - ألوان الشعار
// لايت: نفس ألوان الشعار الأصلية. دارك: نسخة أفتح عشان تبان على الخلفية الغامقة

enum LogoColors {
    static let ear = Color(light: "00696F", dark: "3FB5BB")     // الأذن
    static let dark = Color(light: "092728", dark: "E8F6F6")    // علامة الاستفهام والاهتزاز الكبير
    static let light = Color(light: "7FC4C6", dark: "8FD3D5")   // موجات الصوت والاهتزاز الصغير
}

// MARK: - الشعار

struct LogoView: View {

    var animated = false

    // ألوان الشعار
    var earColor: Color = LogoColors.ear
    var darkColor: Color = LogoColors.dark
    var lightColor: Color = LogoColors.light

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // كم انرسم من كل جزء: 0 ما بدأ، 1 اكتمل
    @State private var ear: CGFloat
    @State private var question: CGFloat
    @State private var sound: CGFloat
    @State private var vibration: CGFloat
    @State private var smallVibration: CGFloat
    @State private var shake: CGFloat = 0     // حركة الاهتزاز يمين ويسار
    @State private var buzz = 0               // يشغّل رجفة الجوال

    init(animated: Bool = false,
         earColor: Color = LogoColors.ear,
         darkColor: Color = LogoColors.dark,
         lightColor: Color = LogoColors.light) {
        self.animated = animated
        self.earColor = earColor
        self.darkColor = darkColor
        self.lightColor = lightColor
        let start: CGFloat = animated ? 0 : 1
        _ear = State(initialValue: start)
        _question = State(initialValue: start)
        _sound = State(initialValue: start)
        _vibration = State(initialValue: start)
        _smallVibration = State(initialValue: start)
    }

    var body: some View {
        GeometryReader { geo in
            let s = LogoPart.scale(for: geo.size)

            ZStack {
                stroke(.sound, lightColor, sound, s)
                stroke(.question, darkColor, question, s)
                stroke(.ear, earColor, ear, s)
                Group {
                    stroke(.vibration, darkColor, vibration, s)
                    stroke(.smallVibration, lightColor, smallVibration, s)
                }
                .offset(x: shake * s)
            }
        }
        .aspectRatio(LogoPart.width / LogoPart.height, contentMode: .fit)
        .sensoryFeedback(.impact(weight: .medium), trigger: buzz)
        .accessibilityElement()
        .accessibilityLabel("شعار التطبيق")
        .accessibilityAddTraits(.isImage)
        .task {
            guard animated else { return }
            await play()
        }
    }

    private func stroke(_ part: LogoPart, _ color: Color, _ progress: CGFloat, _ s: CGFloat) -> some View {
        LogoPartShape(part: part)
            .trim(from: 0, to: progress)
            .stroke(color, style: StrokeStyle(lineWidth: part.lineWidth * s,
                                              lineCap: .round, lineJoin: .round))
    }

    // MARK: الأنيميشن

    private func play() async {
        // إذا المستخدم مفعّل "تقليل الحركة"، يطلع الشعار كامل بدون حركة
        if reduceMotion {
            ear = 1; question = 1; sound = 1; vibration = 1; smallVibration = 1
            return
        }

        // ١. الأذن تنرسم
        withAnimation(.easeInOut(duration: 0.9)) { ear = 1 }
        await wait(0.5)

        // ٢. علامة الاستفهام
        withAnimation(.easeOut(duration: 0.5)) { question = 1 }
        await wait(0.4)

        // ٣. موجات الصوت، وحدة ورا الثانية
        withAnimation(.easeOut(duration: 0.5)) { sound = 1 }
        await wait(0.45)

        // ٤. الاهتزاز
        withAnimation(.easeOut(duration: 0.3)) { vibration = 1 }
        await wait(0.2)
        withAnimation(.easeOut(duration: 0.25)) { smallVibration = 1 }
        await wait(0.2)

        // ٥. يهتز يمين ويسار مع رجفة في الجوال
        buzz += 1
        for i in 0..<6 {
            withAnimation(.linear(duration: 0.05)) { shake = i.isMultiple(of: 2) ? 8 : -8 }
            await wait(0.05)
        }
        withAnimation(.spring(duration: 0.2)) { shake = 0 }
    }

    private func wait(_ seconds: Double) async {
        try? await Task.sleep(for: .seconds(seconds))
    }
}

// MARK: - أجزاء الرسمة

private enum LogoPart {
    case sound, question, ear, vibration, smallVibration

    // مقاس الرسمة الأصلي
    static let originX: CGFloat = 90
    static let originY: CGFloat = 120
    static let width: CGFloat = 710
    static let height: CGFloat = 430

    static func scale(for size: CGSize) -> CGFloat {
        min(size.width / width, size.height / height)
    }

    var lineWidth: CGFloat {
        switch self {
        case .sound: 30
        case .question, .vibration: 32
        case .ear: 38
        case .smallVibration: 28
        }
    }

    var path: Path {
        var p = Path()
        switch self {
        case .sound:
            for (x, top, bottom) in [(118.0, 316.0, 345.0), (172, 270, 396), (227, 295, 370), (281, 252, 412)] {
                p.move(to: CGPoint(x: x, y: top))
                p.addLine(to: CGPoint(x: x, y: bottom))
            }
        case .question:
            p.move(to: CGPoint(x: 406, y: 280))
            p.addCurve(to: CGPoint(x: 450, y: 237), control1: CGPoint(x: 404, y: 252), control2: CGPoint(x: 426, y: 236))
            p.addCurve(to: CGPoint(x: 494, y: 288), control1: CGPoint(x: 478, y: 238), control2: CGPoint(x: 497, y: 258))
            p.addCurve(to: CGPoint(x: 455, y: 373), control1: CGPoint(x: 492, y: 318), control2: CGPoint(x: 468, y: 335))
        case .ear:
            p.move(to: CGPoint(x: 333, y: 242))
            p.addCurve(to: CGPoint(x: 438, y: 152), control1: CGPoint(x: 326, y: 192), control2: CGPoint(x: 375, y: 152))
            p.addCurve(to: CGPoint(x: 562, y: 266), control1: CGPoint(x: 508, y: 152), control2: CGPoint(x: 562, y: 200))
            p.addCurve(to: CGPoint(x: 500, y: 408), control1: CGPoint(x: 562, y: 330), control2: CGPoint(x: 520, y: 368))
            p.addCurve(to: CGPoint(x: 436, y: 512), control1: CGPoint(x: 482, y: 446), control2: CGPoint(x: 486, y: 498))
            p.addLine(to: CGPoint(x: 392, y: 512))
        case .vibration:
            p.addLines([CGPoint(x: 622, y: 238), CGPoint(x: 672, y: 284), CGPoint(x: 622, y: 330),
                        CGPoint(x: 672, y: 376), CGPoint(x: 622, y: 422)])
        case .smallVibration:
            p.addLines([CGPoint(x: 734, y: 288), CGPoint(x: 768, y: 310), CGPoint(x: 736, y: 330),
                        CGPoint(x: 768, y: 352), CGPoint(x: 734, y: 374)])
        }
        return p
    }
}

private struct LogoPartShape: Shape {
    let part: LogoPart

    func path(in rect: CGRect) -> Path {
        let s = LogoPart.scale(for: rect.size)
        let move = CGAffineTransform(translationX: -LogoPart.originX, y: -LogoPart.originY)
            .concatenating(CGAffineTransform(scaleX: s, y: s))
        return part.path.applying(move)
    }
}

// MARK: - الشعار كشريط تحميل

struct LogoProgressView: View, Animatable {

    var progress: CGFloat          // من 0 إلى 1
    var shake: CGFloat = 0         // هزة الاهتزاز في الآخر

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        GeometryReader { geo in
            let s = LogoPart.scale(for: geo.size)

            ZStack {
                line(.ear, LogoColors.ear, 0.0, 0.2, s)
                line(.question, LogoColors.dark, 0.2, 0.4, s)
                line(.sound, LogoColors.light, 0.4, 0.6, s)
                Group {
                    line(.vibration, LogoColors.dark, 0.6, 0.8, s)
                    line(.smallVibration, LogoColors.light, 0.8, 1.0, s)
                }
                .offset(x: shake * s)
            }
        }
        .aspectRatio(LogoPart.width / LogoPart.height, contentMode: .fit)
    }

    // خط باهت، وفوقه الخط اللي يتعبى
    private func line(_ part: LogoPart, _ color: Color,
                      _ start: CGFloat, _ end: CGFloat, _ s: CGFloat) -> some View {
        let filled = min(max((progress - start) / (end - start), 0), 1)
        let style = StrokeStyle(lineWidth: part.lineWidth * s, lineCap: .round, lineJoin: .round)

        return ZStack {
            LogoPartShape(part: part)
                .stroke(color.opacity(0.12), style: style)
            LogoPartShape(part: part)
                .trim(from: 0, to: filled)
                .stroke(color, style: style)
        }
    }
}

// MARK: - المعاينة

#Preview("ثابت") {
    LogoView()
        .frame(width: 260)
        .padding()
}

#Preview("دارك") {
    LogoView()
        .frame(width: 260)
        .padding()
        .background(AppColors.background)
        .preferredColorScheme(.dark)
}

#Preview("متحرك") {
    LogoView(animated: true)
        .frame(width: 260)
        .padding()
}
