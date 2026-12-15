import Foundation
import Observation

@Observable
final class AppModel {
    var store: MockChallengeStore
    var session: SessionStore
    var notifications: NotificationService
    var selectedTab: AppTab = .board
    var celebration: CelebrationEvent?
    var banner: String?

    static var preview: AppModel {
        let store = MockChallengeStore.seeded()
        let session = SessionStore.preview(isAdmin: true)
        return AppModel(store: store, session: session)
    }

    init(store: MockChallengeStore, session: SessionStore) {
        self.store = store
        self.session = session
        self.notifications = NotificationService()
    }

    func showBanner(_ text: String) {
        banner = text
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.4))
            if banner == text { banner = nil }
        }
    }

    func triggerCelebration(_ event: CelebrationEvent) {
        celebration = event
        notifications.scheduleLocal(
            title: event.title,
            body: event.subtitle
        )
    }

    func dismissCelebration() {
        celebration = nil
    }
}

enum AppTab: Hashable {
    case board, chat, profile, archive, admin
}

struct CelebrationEvent: Identifiable, Equatable {
    let id: UUID
    let kind: Kind
    let title: String
    let subtitle: String

    enum Kind: Equatable {
        case ring(goalName: String)
        case allClear
    }

    init(kind: Kind, title: String, subtitle: String) {
        self.id = UUID()
        self.kind = kind
        self.title = title
        self.subtitle = subtitle
    }
}
