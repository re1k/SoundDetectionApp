//
//  SplashView.swift
//  SoundDetectionApp — IPhone/View
//
//  شاشة البداية: خلفية بتدرجات ناعمة من ألوان التطبيق،
//  الشعار يترسم بالأنيميشن، وبعده يطلع "مرحبًا بك" بتأثير التلاشي.
//

import SwiftUI

struct SplashView: View {

    /// يشتغل لما يخلص الأنيميشن، عشان ننتقل للصفحة الرئيسية
    var onFinish: () -> Void = { }

    /// كم ثانية تبقى الشاشة
    var duration: Double = 4.0

    /// متى يبدأ يطلع النص (بعد ما يخلص الشعار تقريبًا)
    var textDelay: Double = 0.8

    @State private var showText = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            SplashBackground()

            VStack(spacing: 40) {
                LogoView(animated: true)
                    .frame(width: 230)

                Text("مرحبًا بك")
                    .font(AppDesign.Fonts.bold)
                    .foregroundStyle(AppColors.teal)
                    .opacity(showText ? 1 : 0)                       // التلاشي
                    .offset(y: showText || reduceMotion ? 0 : 12)    // يطلع لفوق شوي
            }
            .offset(y: -20)
        }
        .task {
            try? await Task.sleep(for: .seconds(textDelay))
            withAnimation(.easeOut(duration: 0.9)) { showText = true }

            try? await Task.sleep(for: .seconds(duration - textDelay))
            onFinish()
        }
    }
}

// MARK: - الخلفية

/// خلفية بتدرجات متداخلة: أبيض فوق، هالة زرقاء حول مركز فاتح، وتركوازي فاتح تحت.
private struct SplashBackground: View {
    var body: some View {
        ZStack {
            // ١. التدرج الأساسي من فوق لتحت
            LinearGradient(
                colors: [.white, AppColors.background, AppColors.surface],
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
