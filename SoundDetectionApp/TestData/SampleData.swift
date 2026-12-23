//
//  SampleData.swift
//  SoundDetectionApp
//
//  Created by Reem Alharbi on 15/07/1448 AH.
//


// Target: iPhone only
// Test data. Remove it from the App file before releasing.
import SwiftData

@MainActor
enum SampleData {

    // A temporary database already filled with alerts.
    // It lives in memory, so your real data is never touched.
    static let container: ModelContainer = {
        do {
            let container = try ModelContainer(
                for: SoundAlert.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            populate(container.mainContext)
            return container
        } catch {
            fatalError("Could not create sample data: \(error)")
        }
    }()

    private static func populate(_ context: ModelContext) {
        // Different values per alert, so you can see each edit screen is separate
        let values: [String: (pattern: Int, color: Int, strength: Double, isOn: Bool)] = [
            "adhan":     (0, 0, 0.40, true),
            "iqama":     (1, 1, 0.55, true),
            "metro":     (2, 2, 0.80, false),
            "calling":   (3, 3, 0.63, true),
            "doorbell":  (4, 0, 0.30, true),
            "danger":    (5, 1, 1.00, true),
            "microwave": (1, 2, 0.20, false)
        ]

        for alert in SoundAlert.defaults() {
            if let value = values[alert.key] {
                alert.pattern = value.pattern
                alert.colorIndex = value.color
                alert.strength = value.strength
                alert.isOn = value.isOn
            }
            context.insert(alert)
        }
    }
}