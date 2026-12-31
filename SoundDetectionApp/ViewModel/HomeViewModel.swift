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
            let existing = try context.fetch(FetchDescriptor<SoundAlert>())
            if !existing.isEmpty {
                // Default alerts that were removed (doorbell, 2026-12-31) go away on devices that saved them
                let retired = existing.filter { SoundAlert.retiredKeys.contains($0.key) }
                retired.forEach { context.delete($0) }
                // Later app versions add default alerts (e.g. email): add only the missing ones
                let have = Set(existing.map(\.key))
                let missing = SoundAlert.defaults().filter { !have.contains($0.key) }
                guard !missing.isEmpty || !retired.isEmpty else { return }
                missing.forEach { context.insert($0) }
                try context.save()
                return
            }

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
