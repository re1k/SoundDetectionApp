//
//  ListeningStatusView.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  `.soundDetection(alerts)` on the home screen: starts listening, keeps the
//  detector in sync with the cards' toggles, and shows a small status bar at the bottom.
//

import SwiftUI

extension View {
    func soundDetection(_ alerts: [SoundAlert]) -> some View {
        modifier(SoundDetectionModifier(alerts: alerts))
    }
}

private struct SoundDetectionModifier: ViewModifier {
    let alerts: [SoundAlert]
    @State private var controller = DetectionController.shared

    private var toggles: [String] { alerts.map { "\($0.key)=\($0.isOn)" } }

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom) { ListeningStatusView(controller: controller) }
            .onAppear {
                controller.update(from: alerts)
                controller.start()
            }
            .onChange(of: toggles) { controller.update(from: alerts) }
    }
}

struct ListeningStatusView: View {
    @Bindable var controller: DetectionController

    var body: some View {
        VStack(spacing: 6) {
            if controller.isTestMode {
                Text("وضع الاختبار: الأذان في أي وقت، والمترو بدون ركوب · اضغط مطولاً للإيقاف")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.orange)
                    .multilineTextAlignment(.center)
            }
            bar
            if !controller.lastHeard.isEmpty {
                       Text(controller.lastHeard)
                           .font(.system(size: 12))
                           .lineLimit(2)
                           .multilineTextAlignment(.center)
                   }
        }
        // Hidden switch for testing / demos
        .onLongPressGesture(minimumDuration: 1.5) { controller.isTestMode.toggle() }
        .sensoryFeedback(.selection, trigger: controller.isTestMode)
        .sensoryFeedback(.success, trigger: controller.lastAlert?.date)
        .accessibilityAction(named: controller.isTestMode ? "إيقاف وضع الاختبار" : "تشغيل وضع الاختبار") {
            controller.isTestMode.toggle()
        }
    }

    private var bar: some View {
        HStack(spacing: AppDesign.Spacing.small) {
            switch controller.state {
            case .listening:
                Image(systemName: "waveform").symbolEffect(.variableColor.iterative)
                Text(statusText)
            case .idle:
                Image(systemName: "ear.trianglebadge.exclamationmark")
                Text("الاستماع متوقف")
                Spacer()
                Button("ابدأ") { controller.start() }
            case .failed(let message):
                Image(systemName: "exclamationmark.triangle")
                Text(message).lineLimit(2)
                Spacer()
                Button("أعد المحاولة") { controller.start() }
            }
        }
        .font(.system(size: AppDesign.FontSize.small, weight: .medium))
        .foregroundStyle(AppColors.teal)
        .padding(.horizontal, AppDesign.Spacing.medium)
        .padding(.vertical, AppDesign.Spacing.small)
        .frame(maxWidth: .infinity)
        .glassEffect(.regular, in: Capsule())
        .padding(.horizontal, AppDesign.Spacing.medium)
    }

    private var statusText: String {
        guard let last = controller.lastAlert else { return "يستمع الآن" }
        return "يستمع الآن · آخر تنبيه: \(last.title) \(last.date.formatted(date: .omitted, time: .shortened))"
    }
}
