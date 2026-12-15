import Foundation
import Observation

@Observable
final class SessionStore {
    var profile: UserProfile
    /// When true and Supabase is configured, prefer remote auth. Preview uses local profile.
    var useRemoteAuth: Bool = false

    static func preview(isAdmin: Bool) -> SessionStore {
        SessionStore(
            profile: UserProfile(
                id: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!,
                displayName: "Trevor",
                age: 28,
                isAdmin: isAdmin,
                createdAt: Date().addingTimeInterval(-86400 * 40)
            )
        )
    }

    init(profile: UserProfile) {
        self.profile = profile
    }

    func setDisplayName(_ name: String?) {
        let trimmed = name?.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.displayName = (trimmed?.isEmpty == false) ? trimmed : nil
    }

    func setAge(_ age: Int) {
        profile.age = max(13, min(age, 120))
    }
}
