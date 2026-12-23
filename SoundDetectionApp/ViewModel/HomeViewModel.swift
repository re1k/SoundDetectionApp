// Target: iPhone only
import SwiftUI
import SwiftData

@Observable
@MainActor
final class HomeViewModel {
    var isEditing = false
    var selectedAlert: SoundAlert?

    func toggleEditing() {
        isEditing.toggle()
    }

    func select(_ alert: SoundAlert) {
        selectedAlert = alert
    }

    // First launch: create the alerts, keeping anything saved before SwiftData
    func seedIfNeeded(context: ModelContext, environment: EnvironmentValues) {
        do {
            guard try context.fetchCount(FetchDescriptor<SoundAlert>()) == 0 else { return }

            let old = AlertSettings.loadAll()
            for alert in SoundAlert.defaults() {
                if let saved = old[alert.key] {
                    alert.pattern = saved.pattern
                    alert.iconIndex = saved.icon
                    alert.strength = saved.strength
                    alert.colorIndex = EditOptions.colors.firstIndex {
                        $0.resolve(in: environment) == saved.color
                    } ?? alert.colorIndex
                }
                context.insert(alert)
            }
            try context.save()
        } catch {
            assertionFailure("Could not create the alerts: \(error)")
        }
    }
}
