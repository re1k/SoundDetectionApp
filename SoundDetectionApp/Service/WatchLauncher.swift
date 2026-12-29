import HealthKit

enum WatchLauncher {
    static let store = HKHealthStore()

    static func start() async {
        do {
            try await store.requestAuthorization(toShare: [.workoutType()], read: [])
            let config = HKWorkoutConfiguration()
            config.activityType = .other
            try await store.startWatchApp(toHandle: config)
        } catch { print("Watch launch failed:", error) }
    }
}
