//
//  ContextProviders.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  Context that decides which model alerts make sense right now:
//  - PrayerTimes: the adhan/iqama alert only fires near prayer time, and tells which one it is.
//  - TransitDetector: the phone is in a vehicle (metro) -> door alerts on, adhan alerts off
//    (train noise sounds like the adhan to the model).
//

import CoreMotion
import Foundation

nonisolated final class PrayerTimes: @unchecked Sendable {

    enum Phase { case adhan, iqama }

    private(set) var today: [Date] = []      // fajr, dhuhr, asr, maghrib, isha
    private var loadedFor: String = ""

    /// Umm al-Qura times for Riyadh from the Aladhan API (method 4), cached per day.
    func refreshIfNeeded() async {
        let f = DateFormatter()
        f.dateFormat = "dd-MM-yyyy"
        let key = f.string(from: .now)
        guard key != loadedFor else { return }
        let url = URL(string: "https://api.aladhan.com/v1/timingsByCity/\(key)?city=Riyadh&country=Saudi%20Arabia&method=4")!
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let d = json["data"] as? [String: Any],
              let t = d["timings"] as? [String: String] else { return }
        let day = Calendar.current.startOfDay(for: .now)
        today = ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"].compactMap { name in
            guard let hm = t[name]?.prefix(5).split(separator: ":"), hm.count == 2,
                  let h = Int(hm[0]), let m = Int(hm[1]) else { return nil }
            return Calendar.current.date(byAdding: .minute, value: h * 60 + m, to: day)
        }
        loadedFor = key
    }

    /// adhan: from 2 min before to 10 min after the prayer time; iqama: 10-30 min after.
    func phase(at now: Date = .now) -> Phase? {
        for t in today {
            let minutes = now.timeIntervalSince(t) / 60
            if (-2...10).contains(minutes) { return .adhan }
            if (10...30).contains(minutes) { return .iqama }
        }
        return nil
    }
}

nonisolated final class TransitDetector: @unchecked Sendable {

    private let manager = CMMotionActivityManager()
    private(set) var inVehicle = false
    private var lastVehicleAt = Date.distantPast
    /// How long door alerts stay on after the last "automotive" reading.
    static let stickySeconds: TimeInterval = 15 * 60

    /// For door alerts: in a vehicle now, or was in the last 15 min (underground the motion
    /// coprocessor often says stationary / unknown, and you walk when changing lines).
    var recentlyInVehicle: Bool { inVehicle || Date.now.timeIntervalSince(lastVehicleAt) < Self.stickySeconds }

    func start() {
        guard CMMotionActivityManager.isActivityAvailable() else { return }
        manager.startActivityUpdates(to: .main) { [weak self] activity in
            guard let activity else { return }
            // the metro shows up as "automotive"; stay "in vehicle" while stationary at a station
            if activity.automotive { self?.inVehicle = true; self?.lastVehicleAt = .now }
            else if activity.walking || activity.running || activity.cycling { self?.inVehicle = false }
        }
    }

    func stop() { manager.stopActivityUpdates() }
}
