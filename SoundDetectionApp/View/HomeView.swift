import SwiftUI
import SwiftData

struct HomeView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.self) private var environment
    @Query(sort: \SoundAlert.sortOrder) private var alerts: [SoundAlert]

    @State private var viewModel = HomeViewModel()
    @State private var isAddingSound = false

    // MARK: الحذف مع "تراجع"
    /// التنبيه اللي انحذف وننتظر شوي قبل ما نمسحه نهائيًا
    @State private var pendingDelete: SoundAlert?
    @State private var deleteTask: Task<Void, Never>?
    @Namespace private var zoom
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    /// عمود واحد إذا الخط كبير جدًا
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: CardLayout.gridSpacing),
              count: typeSize.isAccessibilitySize ? 1 : 2)
    }

    // MARK: القسمين
    /// التنبيهات اللي لها مقطع لغة إشارة
    private var mainAlerts: [SoundAlert] {
        visibleAlerts.filter { SignVideo.exists(for: $0.key) }
    }

    /// التنبيهات اللي أضافها المستخدم (بدون مقطع)
    private var myAlerts: [SoundAlert] {
        visibleAlerts.filter { !SignVideo.exists(for: $0.key) }
    }

    /// كل التنبيهات ما عدا اللي ننتظر حذفه
    private var visibleAlerts: [SoundAlert] {
        alerts.filter { $0 !== pendingDelete }
    }

    /// حذف تنبيه المستخدم (من زر الحذف في صفحة التعديل):
    /// يختفي على طول، وينمسح نهائيًا بعد ثواني إذا ما ضغط "تراجع"
    private func delete(_ alert: SoundAlert) {
        finishDelete()                       // إذا فيه حذف قبله، نكمله أول
        withAnimation { pendingDelete = alert }
        announce("تم حذف \(alert.name). زر تراجع أسفل الشاشة")
        // مستخدم VoiceOver يحتاج وقت أطول عشان يوصل لزر تراجع
        let seconds = voiceOver ? HomeLayout.undoSeconds * 4 : HomeLayout.undoSeconds
        deleteTask = Task {
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }
            finishDelete()
        }
    }

    private func undoDelete() {
        deleteTask?.cancel()
        withAnimation { pendingDelete = nil }
    }

    private func finishDelete() {
        deleteTask?.cancel()
        guard let alert = pendingDelete else { return }
        context.delete(alert)
        try? context.save()
        withAnimation { pendingDelete = nil }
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
                                    .appFont(AppDesign.FontSize.small)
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
                EditSoundView(alert: alert,
                              onDelete: SignVideo.exists(for: alert.key) ? nil : { delete(alert) })
                    .navigationTransition(.zoom(sourceID: alert.key, in: zoom))
            }
            .navigationDestination(isPresented: $isAddingSound) {
                AddSoundView()
            }
            .task {
                viewModel.seedIfNeeded(context: context, environment: environment)
                renameMetroIfNeeded()
                addEmailIfNeeded()
                removeDoorbellIfNeeded()
            }
            // شريط "تراجع" تحت بعد الحذف
            .overlay(alignment: .bottom) {
                if let pendingDelete {
                    undoBar(for: pendingDelete)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .onDisappear { finishDelete() }
            .soundDetection(visibleAlerts)   // listen + send alerts to the watch (Detection/)
        }
    }

    // MARK: - كرت التنبيه (نفسه في القسمين)

    private func card(for alert: SoundAlert) -> some View {
        AlertCard(alert: alert, isEditing: viewModel.isEditing) {
            viewModel.select(alert)
        }
        .matchedTransitionSource(id: alert.key, in: zoom)

        // بدون اهتزاز: الاهتزاز في iOS يعني "اسحب ورتب"، واحنا نبيه يضغط ويعدل
    }

    // MARK: - حذف جرس المنزل
    // ينحذف مرة وحدة من الأجهزة اللي فيها التطبيق من قبل

    private func removeDoorbellIfNeeded() {
        let descriptor = FetchDescriptor<SoundAlert>(predicate: #Predicate { $0.key == "doorbell" })
        guard let doorbell = try? context.fetch(descriptor).first else { return }
        context.delete(doorbell)
        try? context.save()
    }

    // MARK: - اسم المترو الجديد
    // الأجهزة اللي فتحت التطبيق قبل محفوظ فيها الاسم القديم، فنحدثه مرة وحدة

    private func renameMetroIfNeeded() {
        let descriptor = FetchDescriptor<SoundAlert>(predicate: #Predicate { $0.key == "metro" })
        guard let metro = try? context.fetch(descriptor).first,
              metro.name == "تُغلق الأبواب" else { return }
        metro.name = "أبواب القطار تُغلق"
        try? context.save()
    }

    // MARK: - تنبيه "إيميل جديد"
    // ينضاف مرة وحدة إذا ما كان موجود. ويصير من التنبيهات الأساسية
    // أول ما ينحط مقطعه email.mp4 في مجلد المقاطع.

    private func addEmailIfNeeded() {
        let descriptor = FetchDescriptor<SoundAlert>(predicate: #Predicate { $0.key == "email" })
        guard ((try? context.fetchCount(descriptor)) ?? 0) == 0 else { return }

        // أيقونة الرسالة من قائمة الأيقونات إذا موجودة
        let envelopeIndex = AlertIcon.all.firstIndex { icon in
            if case .symbol(let name) = icon { return name.hasPrefix("envelope") }
            return false
        }

        let email = SoundAlert(key: "email", name: "إيميل جديد", theme: .blue,
                               sortOrder: 6, iconIndex: envelopeIndex ?? 0)
        // إذا ما لقينا أيقونة الرسالة في القائمة، نرسمها من هنا
        if envelopeIndex == nil { email.imageName = "email" }

        context.insert(email)
        try? context.save()
    }

    // MARK: - شريط "تراجع"

    private func undoBar(for alert: SoundAlert) -> some View {
        HStack(spacing: AppDesign.Spacing.medium) {
            Image(systemName: "trash")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)

            Text("تم حذف \(alert.name)")
                .appFont(AppDesign.FontSize.small, weight: .semibold)
                .foregroundStyle(AppColors.title)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1)

            Spacer()

            Button("تراجع") {
                undoDelete()
            }
            .appFont(AppDesign.FontSize.small, weight: .bold)
            .foregroundStyle(AppColors.teal)
            .frame(minWidth: 44, minHeight: 44)
        }
        .padding(.horizontal, AppDesign.Spacing.medium)
        .frame(minHeight: 52)
        .glassEffect(.regular, in: Capsule())
        .padding(.horizontal, AppDesign.Spacing.medium)
        .padding(.bottom, AppDesign.Spacing.small)
        .accessibilityElement(children: .contain)
    }

    // MARK: - عنوان القسم

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .appFont(AppDesign.FontSize.title, weight: .bold)
            .foregroundStyle(AppColors.title)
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
                    .appFont(AppDesign.FontSize.small, weight: .semibold)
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
    static let undoSeconds: Double     = 5    // كم ثانية يبقى شريط "تراجع"
}

#Preview {
    HomeView()
        .modelContainer(for: SoundAlert.self, inMemory: true)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
}
