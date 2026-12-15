import Foundation

/// Handles Fri-night lock semantics (America/Phoenix) and fan-out notifications.
/// Preview uses admin "Lock now"; this service also exposes an evaluate() for background refresh.
struct LockScheduleService {
    let timezoneIdentifier: String

    init(timezoneIdentifier: String = "America/Phoenix") {
        self.timezoneIdentifier = timezoneIdentifier
    }

    /// True when local time in challenge TZ is past Friday 23:59 of the recruiting week.
    func shouldAutoLock(challenge: Challenge, now: Date = Date()) -> Bool {
        guard challenge.status == .recruiting else { return false }
        return now >= challenge.recruitingEndsAt
    }

    @MainActor
    func evaluate(
        store: MockChallengeStore,
        notifications: NotificationService,
        banner: (String) -> Void
    ) {
        guard shouldAutoLock(challenge: store.challenge) else { return }
        store.lockChallenge()
        notifications.notifyChallengeLocked(title: store.challenge.title)
        banner("Friday cutoff hit — challenge locked")
    }

    static func nextFridayNight(from date: Date = Date(), timezone: String = "America/Phoenix") -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timezone) ?? .current
        let weekday = calendar.component(.weekday, from: date) // 1=Sun ... 6=Fri
        let daysToFriday = (6 - weekday + 7) % 7
        let friday = calendar.date(byAdding: .day, value: daysToFriday == 0 && calendar.component(.hour, from: date) >= 23 ? 7 : daysToFriday, to: date) ?? date
        var comps = calendar.dateComponents([.year, .month, .day], from: friday)
        comps.hour = 23
        comps.minute = 59
        comps.second = 0
        return calendar.date(from: comps) ?? friday
    }
}
