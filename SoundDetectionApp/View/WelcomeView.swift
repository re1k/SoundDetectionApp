import SwiftUI

// MARK: - وقت شاشة البداية
// غيري الأرقام هنا عشان تتحكمين بطول البداية (بالثواني).

enum SplashTiming {
    static let startDelay: Double  = 0.2   // قبل ما يبدأ رسم الشعار
    static let drawSeconds: Double = 1.4   // رسم الشعار كامل: الأذن والاستفهام والصوت
    static let maxSeconds: Double  = 3.0   // أقصى مدة للبداية كلها، حتى لو النموذج ما خلص تحميل
    static let endDelay: Double    = 0.3   // بعد ما يجهز، وقبل ما تطلع الرئيسية
}

struct SplashView: View {

    /// يشتغل لما يخلص الأنيميشن والنموذج، عشان ننتقل للصفحة الرئيسية
    var onFinish: () -> Void = { }

    /// وقت رسم كل جزء: الأذن، الاستفهام، الصوت
    var partTime: Double = SplashTiming.drawSeconds / 3

    @State private var progress: CGFloat = 0
    @State private var ready = false
    @State private var shake: CGFloat = 0
    @State private var buzz = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            SplashBackground()

            Glow()

            LogoProgressView(progress: progress, shake: shake)
                .frame(width: 210)
                .sensoryFeedback(.impact(weight: .heavy), trigger: buzz)
                .sensoryFeedback(.success, trigger: ready)
                .accessibilityElement()
                .accessibilityLabel("جاري التحميل")

            // ثلاث نقاط تحت الشعار، تختفي لما يجهز
            LoadingDots()
                .offset(y: 110)
                .opacity(ready ? 0 : 1)
        }
        .task { await run() }
    }

    private func run() async {
        let start = Date()
        await wait(SplashTiming.startDelay)   // الشاشة تطلع أول، بعدين يبدأ التحميل
        NameSpotter.shared.loadModel()

        // أول ثلاثة أجزاء، نفس الوقت لكل واحد
        withAnimation(.linear(duration: partTime * 3)) { progress = 0.6 }
        await wait(partTime * 3)

        // آخر جزئين: ينرسمون ويهتزون، ويتكررون لين يخلص التحميل
        repeat {
            if Task.isCancelled { return }
            progress = 0.6
            await wait(0.1)
            withAnimation(.linear(duration: 0.8)) { progress = 1 }
            await wait(0.8)
            await vibrate()
            await wait(0.3)
        } while ModelStatus.shared.isLoading
              && Date().timeIntervalSince(start) < SplashTiming.maxSeconds   // ما نتعدى أقصى مدة

        // جاهز
        withAnimation(.easeOut(duration: 0.3)) { ready = true }
        await wait(SplashTiming.endDelay)
        onFinish()
    }

    // هزة يمين ويسار مع رجفة في الجوال
    private func vibrate() async {
        for i in 0..<6 {
            buzz += 1
            if !reduceMotion {
                withAnimation(.linear(duration: 0.08)) { shake = i.isMultiple(of: 2) ? 8 : -8 }
            }
            await wait(0.08)
        }
        withAnimation(.linear(duration: 0.08)) { shake = 0 }
    }

    private func wait(_ seconds: Double) async {
        try? await Task.sleep(for: .seconds(seconds))
    }
}

// MARK: - هالة تنبض

private struct Glow: View {
    @State private var pulsing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Circle()
            .fill(RadialGradient(
                colors: [AppColors.cardBackground, AppColors.cardBackground.opacity(0.1), AppColors.teal.opacity(0.2),
                         AppColors.blue.opacity(0.01), .clear],
                center: .center, startRadius: 0, endRadius: 300))
            .frame(width: 500, height: 800)
            .scaleEffect(pulsing ? 1.1 : 0.92)
            .opacity(pulsing ? 1 : 0.65)
            .accessibilityHidden(true)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    pulsing = true
                }
            }
    }
}

// MARK: - ثلاث نقاط التحميل

private struct LoadingDots: View {
    @State private var jumping = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(AppColors.teal)
                    .frame(width: 10, height: 10)
                    .offset(y: jumping ? -8 : 0)
                    .opacity(jumping ? 1 : 0.35)
                    // كل نقطة تتأخر شوي عن اللي قبلها
                    .animation(reduceMotion ? nil :
                        .easeInOut(duration: 0.5)
                        .repeatForever(autoreverses: true)
                        .delay(Double(i) * 0.17),
                        value: jumping)
            }
        }
        .accessibilityHidden(true)
        .onAppear { jumping = true }
    }
}

// MARK: - الخلفية
private struct SplashBackground: View {
    var body: some View {
        ZStack {
            // ١. التدرج الأساسي من فوق لتحت
            LinearGradient(
                colors: [AppColors.cardBackground, AppColors.background, AppColors.surface],
                startPoint: .top,
                endPoint: .bottom
            )

            // ٢. الهالة الزرقاء حول المركز
            RadialGradient(
                stops: [
                    .init(color: AppColors.background, location: 0.2),
                    .init(color: AppColors.background, location: 0.32),
                    .init(color: AppColors.surface.opacity(0.90), location: 0.62),
                    .init(color: AppColors.blue.opacity(0.3), location: 1.0)
                ],
                center: UnitPoint(x: 0.5, y: 0.45),
                startRadius: 0,
                endRadius: 380
            )
            .scaleEffect(x: 1, y: 1.15)   // تخليها بيضاوية شوي مثل التصميم
        }
        .ignoresSafeArea()
    }
}


// MARK: - المعاينة

#Preview {
    SplashView()
}
