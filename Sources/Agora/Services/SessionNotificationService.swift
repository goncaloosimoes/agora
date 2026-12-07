import Foundation
import UserNotifications

@MainActor
protocol SessionNotifying {
    func notifySessionCompleted(_ session: TimerSession)
}

@MainActor
final class SessionNotificationService: NSObject, SessionNotifying, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    func requestAuthorization() {
        center.requestAuthorization(options: [.alert, .sound]) { _, error in
            if let error {
                NSLog("Unable to request notification authorization: %@", error.localizedDescription)
            }
        }
    }

    func notifySessionCompleted(_ session: TimerSession) {
        let content = UNMutableNotificationContent()
        content.title = notificationTitle(for: session)
        content.body = notificationBody(for: session)
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        center.add(request) { error in
            if let error {
                NSLog("Unable to deliver session notification: %@", error.localizedDescription)
            }
        }
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    private func notificationTitle(for session: TimerSession) -> String {
        switch session {
        case .focus:
            return "Focus session complete"
        case .shortBreak:
            return "Short break complete"
        case .longBreak:
            return "Long break complete"
        }
    }

    private func notificationBody(for session: TimerSession) -> String {
        switch session {
        case .focus:
            return "Great work. Take a break."
        case .shortBreak, .longBreak:
            return "Break's over. Ready to focus?"
        }
    }
}
