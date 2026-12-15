import Foundation
import Observation
import UserNotifications

@Observable
final class NotificationService {
    private(set) var authorizationGranted = false

    func requestPermissionIfNeeded() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .notDetermined:
            do {
                authorizationGranted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            } catch {
                authorizationGranted = false
            }
        case .authorized, .provisional, .ephemeral:
            authorizationGranted = true
        default:
            authorizationGranted = false
        }
    }

    func scheduleLocal(title: String, body: String, delay: TimeInterval = 0.4) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(delay, 0.1), repeats: false)
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }

    func notifyChallengeLocked(title: String) {
        scheduleLocal(
            title: "Challenge locked in",
            body: "\(title) is set. Saturday you’re on — earn those beers."
        )
    }

    func notifyRingClosed(goalName: String) {
        scheduleLocal(
            title: "Ring closed",
            body: "\(goalName) is cooked. Keep the board moving."
        )
    }

    func notifyAllClear() {
        scheduleLocal(
            title: "All rings closed",
            body: "The crew cleared the board. Celebration mode unlocked."
        )
    }

    func notifyOptInAsk(title: String) {
        scheduleLocal(
            title: "This week’s challenge",
            body: "Want in on \(title)? Opt in so the totals stay fair."
        )
    }
}
