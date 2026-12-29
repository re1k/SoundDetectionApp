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
                VStack(spacing: HomeLayout.sectionSpacing) {

                    // ١. التنبيهات الأساسية
                    if !mainAlerts.isEmpty {
                        VStack(spacing: HomeLayout.titleToCards) {
                            sectionHeader("التنبيهات الأساسية")

                            // وقت التعديل: سطر يشرح وش يسوي المستخدم
                            if viewModel.isEditing {
                                Label("اضغط على أي تنبيه لتعديل إعداداته", systemImage: "hand.tap")
                                    .font(.system(size: AppDesign.FontSize.small))
                                    .foregroundStyle(AppColors.teal)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 4)
                                    .transition(.opacity)
                            }

                            LazyVGrid(columns: columns, spacing: CardLayout.gridSpacing) {
                                ForEach(mainAlerts) { alert in
                                    card(for: alert)
                                }
                            }
                        }
                    }

                    // ٢. تنبيهاتي
                    VStack(spacing: HomeLayout.titleToCards) {
                        sectionHeader("تنبيهاتي")

                        LazyVGrid(columns: columns, spacing: CardLayout.gridSpacing) {
                            ForEach(myAlerts) { alert in
                                card(for: alert)
                            }
                            addCard
                        }
                    }
                }
                .padding(.horizontal, AppDesign.Spacing.medium)
                .padding(.top, HomeLayout.topPadding)
                .padding(.bottom, AppDesign.Spacing.large)
            }
            .background(AppColors.background)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // زر التعديل فوق العنوان على اليمين
                // (بداية الشريط = يمين الشاشة بالعربي)
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation { viewModel.toggleEditing() }
                    } label: {
                        Image(systemName: viewModel.isEditing ? "checkmark" : "slider.horizontal.3")
                            .foregroundStyle(AppColors.teal)
                    }
                    .accessibilityLabel(viewModel.isEditing ? "تم" : "تعديل")
                }
            }
            #endif
            // The tapped card grows into its edit screen
            .navigationDestination(item: $viewModel.selectedAlert) { alert in
                EditSoundView(alert: alert)
                    .navigationTransition(.zoom(sourceID: alert.key, in: zoom))
            }
            .navigationDestination(isPresented: $isAddingSound) {
                AddSoundView()
            }
            .task { await WatchLauncher.start() }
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
        // ضغطة طويلة على الكرت: قائمة iOS المعتادة فيها "تعديل"
        .contextMenu {
            Button {
                viewModel.select(alert)
            } label: {
                Label("تعديل", systemImage: "pencil")
            }
        }
        // بدون اهتزاز: الاهتزاز في iOS يعني "اسحب ورتب"، واحنا نبيه يضغط ويعدل
    }

    // MARK: - عنوان القسم

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: AppDesign.FontSize.title, weight: .bold))
            .foregroundStyle(.black)
            .accessibilityAddTraits(.isHeader)
            .frame(maxWidth: .infinity, alignment: .leading)   // يمين الشاشة بالعربي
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

// MARK: - المسافات في الصفحة الرئيسية
// العبي بالأرقام هنا لين يصير التوزيع مرتاح لعينك.

enum HomeLayout {
    static let topPadding: CGFloat     = 8    // المسافة فوق أول عنوان
    static let titleToCards: CGFloat   = 12   // بين العنوان والكروت اللي تحته
    static let sectionSpacing: CGFloat = 32   // بين القسم الأول والثاني
}

#Preview {
    HomeView()
        .modelContainer(for: SoundAlert.self, inMemory: true)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
}
