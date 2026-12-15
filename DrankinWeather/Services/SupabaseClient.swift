import Foundation

/// Lightweight config + stubs. Live supabase-swift wiring lands when a project is connected.
enum SupabaseConfig {
    static var urlString: String {
        Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String ?? ""
    }

    static var anonKey: String {
        Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String ?? ""
    }

    static var isConfigured: Bool {
        let url = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        let key = anonKey.trimmingCharacters(in: .whitespacesAndNewlines)
        return !url.isEmpty
            && !key.isEmpty
            && !url.contains("YOUR_")
            && !key.contains("YOUR_")
    }
}

protocol ChallengeRepository: AnyObject {
    var challenge: Challenge { get }
    var goals: [ChallengeGoal] { get }
    var optIns: [ChallengeOptIn] { get }
    var contributions: [Contribution] { get }
    var messages: [ChatMessage] { get }
    var archived: [ArchivedChallenge] { get }
    var profilesById: [UUID: UserProfile] { get }

    func progress(for goal: ChallengeGoal) -> GoalProgress
    func allProgress() -> [GoalProgress]
    func optIn(userId: UUID)
    func isOptedIn(userId: UUID) -> Bool
    func addContribution(goalId: UUID, userId: UUID, amount: Double) -> (Contribution, [CelebrationEvent.Kind])
    func updateContribution(id: UUID, amount: Double, userId: UUID) throws
    func lockChallenge()
    func markLive()
    func markCompleteIfNeeded() -> Bool
    func sendMessage(userId: UUID, title: String, body: String)
    func upsertGoal(_ goal: ChallengeGoal)
    func removeGoal(id: UUID)
    func updateChallengeTitle(_ title: String)
    func publishRecruiting()
    func personalTotal(userId: UUID, challengeId: UUID?) -> Double
    func challengesParticipated(userId: UUID) -> Int
    func weeklyOptInStreak(userId: UUID) -> Int
    func attributionPercent(userId: UUID) -> Double
}

enum ContributionError: LocalizedError {
    case notFound
    case notEditable
    case notOwner
    case underageAlcohol

    var errorDescription: String? {
        switch self {
        case .notFound: "Contribution not found."
        case .notEditable: "Edits are only allowed within 30 minutes."
        case .notOwner: "You can only edit your own logs."
        case .underageAlcohol: "Alcohol goals unlock at 21."
        }
    }
}
