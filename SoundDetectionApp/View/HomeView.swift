import SwiftUI
import SwiftData

struct HomeView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.self) private var environment
    @Query(sort: \SoundAlert.sortOrder) private var alerts: [SoundAlert]

    @State private var viewModel = HomeViewModel()
    @State private var isAddingSound = false
    @Namespace private var zoom

    private let columns = [
        GridItem(.flexible(), spacing: CardLayout.gridSpacing),
        GridItem(.flexible(), spacing: CardLayout.gridSpacing),
    ]

    // MARK: القسمين
    /// التنبيهات اللي لها مقطع لغة إشارة
    private var mainAlerts: [SoundAlert] {
        alerts.filter { SignVideo.exists(for: $0.key) }
    }

    /// التنبيهات اللي أضافها المستخدم (بدون مقطع)
    private var myAlerts: [SoundAlert] {
        alerts.filter { !SignVideo.exists(for: $0.key) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppDesign.Spacing.medium) {

                    // ١. التنبيهات الأساسية
                    if !mainAlerts.isEmpty {
                        sectionHeader("التنبيهات الأساسية", note: "مع شرح بلغة الإشارة")

                        LazyVGrid(columns: columns, spacing: CardLayout.gridSpacing) {
                            ForEach(mainAlerts) { alert in
                                card(for: alert)
                            }
                        }
                    }

                    // ٢. تنبيهاتي
                    sectionHeader("تنبيهاتي", note: "اللي أضفتها أنت")
                        .padding(.top, AppDesign.Spacing.small)

                    LazyVGrid(columns: columns, spacing: CardLayout.gridSpacing) {
                        ForEach(myAlerts) { alert in
                            card(for: alert)
                        }
                        addCard
                    }
                }
                .padding(.horizontal, AppDesign.Spacing.medium)
                .padding(.vertical, AppDesign.Spacing.small)
            }
            .background(AppColors.background)
            .navigationTitle("الرئيسية")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                // العنوان في الوسط
                ToolbarItem(placement: .principal) {
                    Text("الرئيسية")
                        .font(AppDesign.Fonts.bold)
                        .foregroundStyle(AppColors.primaryText)
                }
                // زر التعديل
                ToolbarItem(placement: .navigation) {
                    Button {
                        viewModel.toggleEditing()
                    } label: {
                        Image(systemName: viewModel.isEditing ? "checkmark" : "slider.horizontal.3")
                            .foregroundStyle(AppColors.teal)
                    }
                    .accessibilityLabel(viewModel.isEditing ? "تم" : "تعديل")
                }
                // زر الإضافة
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isAddingSound = true
                    } label: {
                        Image(systemName: "plus")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(AppColors.teal)
                    }
                    .accessibilityLabel("إضافة تنبيه")
                }
            }
            // The tapped card grows into its edit screen
            .navigationDestination(item: $viewModel.selectedAlert) { alert in
                EditSoundView(alert: alert)
                    .navigationTransition(.zoom(sourceID: alert.key, in: zoom))
            }
            .navigationDestination(isPresented: $isAddingSound) {
                AddSoundView()
            }
            .task {
                viewModel.seedIfNeeded(context: context, environment: environment)
            }
            .soundDetection(alerts)   // listen + send alerts to the watch (Detection/)
        }
    }

    // MARK: - كرت التنبيه (نفسه في القسمين)

    private func card(for alert: SoundAlert) -> some View {
        AlertCard(alert: alert, isEditing: viewModel.isEditing) {
            viewModel.select(alert)
        }
        .matchedTransitionSource(id: alert.key, in: zoom)
        .jiggle(viewModel.isEditing, direction: alert.sortOrder.isMultiple(of: 2) ? 1 : -1)
    }

    // MARK: - عنوان القسم

    private func sectionHeader(_ title: String, note: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: AppDesign.FontSize.regular, weight: .bold))
                .foregroundStyle(.black)
                .accessibilityAddTraits(.isHeader)

            Spacer()

        }
        .padding(.horizontal, 4)
    }

    // MARK: - كرت "أضف تنبيه" المنقط

    private var addCard: some View {
        Button {
            isAddingSound = true
        } label: {
            VStack(spacing: 4) {
                Image(systemName: "plus")
                    .font(.system(size: AppDesign.FontSize.medium, weight: .semibold))
                Text("أضف تنبيه")
                    .font(.system(size: AppDesign.FontSize.small, weight: .semibold))
            }
            .foregroundStyle(AppColors.teal)
            .frame(maxWidth: .infinity, minHeight: 90)
            .background(
                RoundedRectangle(cornerRadius: CardLayout.cardRadius, style: .continuous)
                    .strokeBorder(AppColors.teal.opacity(0.4), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
            )
            .contentShape(RoundedRectangle(cornerRadius: CardLayout.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .opacity(viewModel.isEditing ? 0 : 1)   // يختفي وقت التعديل
        .disabled(viewModel.isEditing)
        .accessibilityLabel("إضافة تنبيه")
    }
}

#Preview {
    HomeView()
        .modelContainer(for: SoundAlert.self, inMemory: true)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
}
