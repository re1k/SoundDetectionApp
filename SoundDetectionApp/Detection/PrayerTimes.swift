//
//  PrayerTimes.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  Umm al-Qura prayer times computed on the phone (no internet), and whether "now" is near one.
//  Same math as deaf-app/data_pipeline/prayer_times.py (checked against the Aladhan API, method 4:
//  within 1.4 min in Riyadh, Jeddah, Dammam and Tabuk over four seasons). Keep the two in sync.
//
//  Near a prayer time the adhan rule relaxes (config.json custom_rules.call.prayer_time);
//  the rest of the day the strict rule still works, so this is never a gate.
//

import CoreLocation
import Foundation

nonisolated enum PrayerTimes {

    /// Fajr, Dhuhr, Asr, Maghrib, Isha of the UTC calendar day that contains `day`.
    /// Umm al-Qura: Fajr 18.5 deg, Asr shadow factor 1, Isha = Maghrib + 90 min (120 in Ramadan).
    static func times(on day: Date, latitude lat: Double, longitude lng: Double, ramadan: Bool) -> [Date] {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let midnight = utc.startOfDay(for: day)
        let j2000 = utc.date(from: DateComponents(year: 2000, month: 1, day: 1))!
        let jd = (midnight.timeIntervalSince(j2000) / 86400).rounded() + 2451544.5

        let (decl, eqt) = sun(julianDay: jd + 0.5 - lng / 360)    // sun at local noon
        let noon = 12 - lng / 15 - eqt                              // UTC hours
        let asrAltitude = deg(atan(1 / (1 + tan(rad(abs(lat - decl))))))
        let maghrib = noon + hourAngle(lat, decl, -0.833)
        let hours = [
            noon - hourAngle(lat, decl, -18.5),         // fajr
            noon,                                       // dhuhr
            noon + hourAngle(lat, decl, asrAltitude),   // asr
            maghrib,                                    // maghrib
            maghrib + (ramadan ? 2.0 : 1.5),            // isha
        ]
        return hours.map { midnight.addingTimeInterval($0 * 3600) }
    }

    /// Is `now` within `window` minutes (e.g. -5...25) of any prayer time?
    static func isNear(_ now: Date, latitude: Double, longitude: Double, window: ClosedRange<Double>) -> Bool {
        let ramadan = Calendar(identifier: .islamicUmmAlQura).component(.month, from: now) == 9
        // yesterday / today / tomorrow (UTC days), so windows around midnight are not missed
        for offset in [-1.0, 0, 1] {
            let day = now.addingTimeInterval(offset * 86400)
            for t in times(on: day, latitude: latitude, longitude: longitude, ramadan: ramadan) {
                if window.contains(now.timeIntervalSince(t) / 60) { return true }
            }
        }
        return false
    }

    // MARK: astronomy (praytimes.org)

    private static func sun(julianDay jd: Double) -> (declination: Double, equationOfTime: Double) {
        let d = jd - 2451545.0
        let g = rad(fmod(357.529 + 0.98560028 * d, 360))
        let q = fmod(280.459 + 0.98564736 * d, 360)
        let lambda = rad(fmod(q + 1.915 * sin(g) + 0.020 * sin(2 * g), 360))
        let e = rad(23.439 - 0.00000036 * d)
        let ra = deg(atan2(cos(e) * sin(lambda), cos(lambda))) / 15
        let decl = deg(asin(sin(e) * sin(lambda)))
        var eqt = q / 15 - positiveMod(ra, 24)
        eqt = positiveMod(eqt + 12, 24) - 12
        return (decl, eqt)
    }

    /// Hours between noon and the moment the sun is at `altitude` degrees.
    private static func hourAngle(_ lat: Double, _ decl: Double, _ altitude: Double) -> Double {
        let p = rad(lat), dl = rad(decl)
        let c = (sin(rad(altitude)) - sin(p) * sin(dl)) / (cos(p) * cos(dl))
        return deg(acos(min(1, max(-1, c)))) / 15
    }

    private static func rad(_ x: Double) -> Double { x * .pi / 180 }
    private static func deg(_ x: Double) -> Double { x * 180 / .pi }
    private static func positiveMod(_ x: Double, _ m: Double) -> Double { let r = fmod(x, m); return r < 0 ? r + m : r }
}

/// Where the user is, for prayer times. Riyadh until a location arrives; the last one is remembered.
nonisolated final class PrayerClock: @unchecked Sendable {

    static let shared = PrayerClock()
    static let riyadh = (latitude: 24.7136, longitude: 46.6753)

    private let lock = NSLock()
    private var latitude: Double
    private var longitude: Double

    private init() {
        let d = UserDefaults.standard
        if d.object(forKey: "prayerLatitude") != nil {
            latitude = d.double(forKey: "prayerLatitude")
            longitude = d.double(forKey: "prayerLongitude")
        } else {
            (latitude, longitude) = Self.riyadh
        }
    }

    func setLocation(latitude: Double, longitude: Double) {
        lock.withLock { (self.latitude, self.longitude) = (latitude, longitude) }
        UserDefaults.standard.set(latitude, forKey: "prayerLatitude")
        UserDefaults.standard.set(longitude, forKey: "prayerLongitude")
    }

    func isNearPrayer(_ now: Date = .now, window: ClosedRange<Double>) -> Bool {
        let (lat, lng) = lock.withLock { (latitude, longitude) }
        return PrayerTimes.isNear(now, latitude: lat, longitude: lng, window: window)
    }
}

/// Asks once for the city-level location (when in use). If the user says no, Riyadh stays.
final class PrayerLocation: NSObject, CLLocationManagerDelegate {

    static let shared = PrayerLocation()
    private let manager = CLLocationManager()

    func refresh() {
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyReduced   // a city is enough for prayer times
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: manager.requestLocation()
        default: break
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        if status == .authorizedWhenInUse || status == .authorizedAlways { manager.requestLocation() }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let c = locations.last?.coordinate else { return }
        PrayerClock.shared.setLocation(latitude: c.latitude, longitude: c.longitude)
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("prayer location failed, keeping the last one:", error.localizedDescription)
    }
}
