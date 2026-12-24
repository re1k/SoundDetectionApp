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

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: CardLayout.gridSpacing) {
                    ForEach(alerts) { alert in
                        AlertCard(alert: alert, isEditing: viewModel.isEditing) {
                            viewModel.select(alert)
                        }
                        .matchedTransitionSource(id: alert.key, in: zoom)
                        .jiggle(viewModel.isEditing, direction: alert.sortOrder.isMultiple(of: 2) ? 1 : -1)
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
}

#Preview {
    HomeView()
        .modelContainer(for: SoundAlert.self, inMemory: true)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
}
