import Foundation

enum ChallengeStatus: String, Codable, CaseIterable, Identifiable {
    case draft, recruiting, locked, live, complete

    var id: String { rawValue }

    var label: String {
        switch self {
        case .draft: "Draft"
        case .recruiting: "Recruiting"
        case .locked: "Locked"
        case .live: "Live Saturday"
        case .complete: "Complete"
        }
    }
}

struct UserProfile: Identifiable, Codable, Equatable {
    var id: UUID
    var displayName: String?
    var age: Int
    var isAdmin: Bool
    var createdAt: Date

    var resolvedName: String { displayName ?? "Anonymous" }
    var isAnonymous: Bool { displayName == nil || displayName?.isEmpty == true }
    var canLogAlcohol: Bool { age >= 21 }
}

struct Challenge: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var status: ChallengeStatus
    var recruitingEndsAt: Date
    var liveAt: Date
    var timezone: String
    var createdBy: UUID
    var inviteCode: String
}

struct ChallengeGoal: Identifiable, Codable, Equatable {
    var id: UUID
    var challengeId: UUID
    var name: String
    var unit: String
    var perPersonTarget: Double
    var lockedTarget: Double?
    var requiresAge21: Bool
    var sortOrder: Int
    var symbolName: String
    var ringHue: Double

    func target(optInCount: Int) -> Double {
        if let lockedTarget { return lockedTarget }
        return perPersonTarget * Double(max(optInCount, 0))
    }
}

struct ChallengeOptIn: Identifiable, Codable, Equatable {
    var id: UUID
    var challengeId: UUID
    var userId: UUID
    var joinedAt: Date
}

struct Contribution: Identifiable, Codable, Equatable {
    var id: UUID
    var challengeId: UUID
    var goalId: UUID
    var userId: UUID
    var amount: Double
    var createdAt: Date

    var editableUntil: Date { createdAt.addingTimeInterval(30 * 60) }
    var isEditable: Bool { Date() < editableUntil }
}

struct ChatMessage: Identifiable, Codable, Equatable {
    var id: UUID
    var challengeId: UUID
    var userId: UUID
    var title: String?
    var body: String
    var createdAt: Date
    var likeCount: Int = 0
    var commentCount: Int = 0
    var viewCount: Int = 0

    var displayTitle: String {
        if let title, !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return title
        }
        let trimmed = body.trimmingCharacters(in: .whitespacesAndNewlines)
        if let period = trimmed.firstIndex(of: ".") {
            let head = String(trimmed[..<period])
            if head.count >= 8 { return head }
        }
        if trimmed.count <= 42 { return trimmed }
        return String(trimmed.prefix(42)).trimmingCharacters(in: .whitespacesAndNewlines) + "…"
    }
}

struct GoalProgress: Identifiable, Equatable {
    var goal: ChallengeGoal
    var currentTotal: Double
    var target: Double

    var id: UUID { goal.id }
    var remaining: Double { max(target - currentTotal, 0) }
    var fraction: Double {
        guard target > 0 else { return 0 }
        return min(currentTotal / target, 1)
    }
    var isClosed: Bool { target > 0 && currentTotal >= target }
}

struct ArchivedChallenge: Identifiable, Equatable {
    var challenge: Challenge
    var goals: [GoalProgress]
    var yourContribution: Double

    var id: UUID { challenge.id }
}
