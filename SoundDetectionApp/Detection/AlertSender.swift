//
//  AlertSender.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  Sends one detected sound to the watch.
//  Watch app reachable -> WCSession message (arrives at once, the watch shows its alert screen).
//  Not reachable       -> local notification on the iPhone, which iOS mirrors to the watch.
//
//  Uses WCSession.default, which PhoneSync already activates; it does not replace PhoneSync as delegate.
//

import UserNotifications
import WatchConnectivity

enum AlertSender {

    static func requestNotificationPermission() {
        let category = UNNotificationCategory(
            identifier: "SOUND_ALERT",
            actions: [],
            intentIdentifiers: [],
            options: []
        )

        UNUserNotificationCenter.current()
            .setNotificationCategories([category])

        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound]) { granted, error in
                print("Notification permission:", granted)
                if let error {
                    print("Notification error:", error)
                }
            }
    }

    static func send(key: String, title: String) {
        let message: [String: Any] = ["alert": key, "title": title, "date": Date.now.timeIntervalSince1970]
        let session = WCSession.default
        print("SEND \(key): activated=\(session.activationState == .activated) installed=\(session.isWatchAppInstalled) reachable=\(session.isReachable)")
        if WCSession.isSupported(), session.activationState == .activated, session.isReachable {
            session.sendMessage(message, replyHandler: nil) { _ in
                notify(key: key, title: title)
            }
        } else {
            notify(key: key, title: title)
        }
    }

    nonisolated private static func notify(key: String, title: String) {
        if WCSession.default.activationState == .activated {
            WCSession.default.transferUserInfo(["alert": key, "date": Date.now.timeIntervalSince1970])
        }
        
        let content = UNMutableNotificationContent()

        content.title = title
        content.body = "تم التعرف على الصوت"
        content.sound = .default

        content.categoryIdentifier = "SOUND_ALERT"

        content.userInfo = [
            "alert": key
        ]

        content.interruptionLevel = .timeSensitive

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }
}
