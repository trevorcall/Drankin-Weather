import Foundation
import Observation

@Observable
final class MockChallengeStore: ChallengeRepository {
    var challenge: Challenge
    var goals: [ChallengeGoal]
    var optIns: [ChallengeOptIn]
    var contributions: [Contribution]
    var messages: [ChatMessage]
    var archived: [ArchivedChallenge]
    var profilesById: [UUID: UserProfile]

    private let previewUserId = UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!

    static func seeded() -> MockChallengeStore {
        MockChallengeStore()
    }

    init() {
        let challengeId = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
        let adminId = UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!
        let alex = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
        let sam = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!
        let jordan = UUID(uuidString: "44444444-4444-4444-4444-444444444444")!

        let now = Date()
        let cal = Calendar.current

        challenge = Challenge(
            id: challengeId,
            title: "Earn Your Beers — Week 12",
            status: .live,
            recruitingEndsAt: cal.date(byAdding: .day, value: -1, to: now) ?? now,
            liveAt: cal.startOfDay(for: now),
            timezone: "America/Phoenix",
            createdBy: adminId,
            inviteCode: "DRANKIN"
        )

        let pushups = ChallengeGoal(
            id: UUID(uuidString: "AAAA0001-0000-0000-0000-000000000001")!,
            challengeId: challengeId,
            name: "Push-ups",
            unit: "reps",
            perPersonTarget: 50,
            lockedTarget: 200,
            requiresAge21: false,
            sortOrder: 0,
            symbolName: "figure.strengthtraining.traditional",
            ringHue: 0.02
        )
        let pullups = ChallengeGoal(
            id: UUID(uuidString: "AAAA0001-0000-0000-0000-000000000002")!,
            challengeId: challengeId,
            name: "Pull-ups",
            unit: "reps",
            perPersonTarget: 25,
            lockedTarget: 100,
            requiresAge21: false,
            sortOrder: 1,
            symbolName: "figure.climbing",
            ringHue: 0.55
        )
        let plank = ChallengeGoal(
            id: UUID(uuidString: "AAAA0001-0000-0000-0000-000000000003")!,
            challengeId: challengeId,
            name: "Plank",
            unit: "mins",
            perPersonTarget: 5,
            lockedTarget: 20,
            requiresAge21: false,
            sortOrder: 2,
            symbolName: "timer",
            ringHue: 0.38
        )
        let beers = ChallengeGoal(
            id: UUID(uuidString: "AAAA0001-0000-0000-0000-000000000004")!,
            challengeId: challengeId,
            name: "Beers",
            unit: "beers",
            perPersonTarget: 2,
            lockedTarget: 8,
            requiresAge21: true,
            sortOrder: 3,
            symbolName: "mug.fill",
            ringHue: 0.12
        )
        let dogs = ChallengeGoal(
            id: UUID(uuidString: "AAAA0001-0000-0000-0000-000000000005")!,
            challengeId: challengeId,
            name: "Hot dogs",
            unit: "dogs",
            perPersonTarget: 2,
            lockedTarget: 8,
            requiresAge21: false,
            sortOrder: 4,
            symbolName: "fork.knife",
            ringHue: 0.08
        )
        goals = [pushups, pullups, plank, beers, dogs]

        optIns = [
            ChallengeOptIn(id: UUID(), challengeId: challengeId, userId: adminId, joinedAt: now.addingTimeInterval(-86400 * 2)),
            ChallengeOptIn(id: UUID(), challengeId: challengeId, userId: alex, joinedAt: now.addingTimeInterval(-86400 * 2 + 3600)),
            ChallengeOptIn(id: UUID(), challengeId: challengeId, userId: sam, joinedAt: now.addingTimeInterval(-86400 * 1.5)),
            ChallengeOptIn(id: UUID(), challengeId: challengeId, userId: jordan, joinedAt: now.addingTimeInterval(-86400))
        ]

        contributions = [
            Contribution(id: UUID(), challengeId: challengeId, goalId: pushups.id, userId: alex, amount: 60, createdAt: now.addingTimeInterval(-7200)),
            Contribution(id: UUID(), challengeId: challengeId, goalId: pushups.id, userId: adminId, amount: 50, createdAt: now.addingTimeInterval(-5400)),
            Contribution(id: UUID(), challengeId: challengeId, goalId: pushups.id, userId: sam, amount: 40, createdAt: now.addingTimeInterval(-4000)),
            Contribution(id: UUID(), challengeId: challengeId, goalId: pullups.id, userId: jordan, amount: 30, createdAt: now.addingTimeInterval(-3800)),
            Contribution(id: UUID(), challengeId: challengeId, goalId: pullups.id, userId: alex, amount: 25, createdAt: now.addingTimeInterval(-3000)),
            Contribution(id: UUID(), challengeId: challengeId, goalId: plank.id, userId: sam, amount: 8, createdAt: now.addingTimeInterval(-2800)),
            Contribution(id: UUID(), challengeId: challengeId, goalId: plank.id, userId: adminId, amount: 6, createdAt: now.addingTimeInterval(-2000)),
            Contribution(id: UUID(), challengeId: challengeId, goalId: beers.id, userId: alex, amount: 2, createdAt: now.addingTimeInterval(-1800)),
            Contribution(id: UUID(), challengeId: challengeId, goalId: beers.id, userId: sam, amount: 2, createdAt: now.addingTimeInterval(-1200)),
            Contribution(id: UUID(), challengeId: challengeId, goalId: dogs.id, userId: jordan, amount: 3, createdAt: now.addingTimeInterval(-900)),
            Contribution(id: UUID(), challengeId: challengeId, goalId: dogs.id, userId: adminId, amount: 2, createdAt: now.addingTimeInterval(-600))
        ]

        messages = [
            ChatMessage(
                id: UUID(),
                challengeId: challengeId,
                userId: alex,
                title: "Park meetup at 9",
                body: "Hit the park at 9 — bring a mat for planks. Anyone joining for the morning block before work?",
                createdAt: now.addingTimeInterval(-5000),
                likeCount: 4,
                commentCount: 2,
                viewCount: 38
            ),
            ChatMessage(
                id: UUID(),
                challengeId: challengeId,
                userId: sam,
                title: "Push-up ring almost cooked",
                body: "We’re a few dozen short. Who’s finishing the push-up ring tonight so we can lock beers?",
                createdAt: now.addingTimeInterval(-3200),
                likeCount: 7,
                commentCount: 5,
                viewCount: 61
            ),
            ChatMessage(
                id: UUID(),
                challengeId: challengeId,
                userId: adminId,
                title: "Beers after the last ring",
                body: "Rules are rules. Last ring closes → crew drinks. Keep logging clean numbers.",
                createdAt: now.addingTimeInterval(-1500),
                likeCount: 11,
                commentCount: 3,
                viewCount: 94
            ),
            ChatMessage(
                id: UUID(),
                challengeId: challengeId,
                userId: jordan,
                title: "Quiet grind check-in",
                body: "Anonymous energy today. Just logging reps and staying out of the group chat drama.",
                createdAt: now.addingTimeInterval(-800),
                likeCount: 2,
                commentCount: 0,
                viewCount: 19
            )
        ]

        profilesById = [
            adminId: UserProfile(id: adminId, displayName: "Trevor", age: 28, isAdmin: true, createdAt: now.addingTimeInterval(-86400 * 40)),
            alex: UserProfile(id: alex, displayName: "Alex", age: 26, isAdmin: false, createdAt: now.addingTimeInterval(-86400 * 20)),
            sam: UserProfile(id: sam, displayName: "Sam", age: 31, isAdmin: false, createdAt: now.addingTimeInterval(-86400 * 18)),
            jordan: UserProfile(id: jordan, displayName: nil, age: 24, isAdmin: false, createdAt: now.addingTimeInterval(-86400 * 10))
        ]

        let pastId = UUID()
        let past = Challenge(
            id: pastId,
            title: "Week 11 — Ski & Smoke",
            status: .complete,
            recruitingEndsAt: now.addingTimeInterval(-86400 * 9),
            liveAt: now.addingTimeInterval(-86400 * 8),
            timezone: "America/Phoenix",
            createdBy: adminId,
            inviteCode: "OLDWEEK"
        )
        let pastGoals = [
            ChallengeGoal(
                id: UUID(),
                challengeId: pastId,
                name: "Ski runs",
                unit: "runs",
                perPersonTarget: 3,
                lockedTarget: 12,
                requiresAge21: false,
                sortOrder: 0,
                symbolName: "mountain.2.fill",
                ringHue: 0.58
            ),
            ChallengeGoal(
                id: UUID(),
                challengeId: pastId,
                name: "Push-ups",
                unit: "reps",
                perPersonTarget: 50,
                lockedTarget: 200,
                requiresAge21: false,
                sortOrder: 1,
                symbolName: "figure.strengthtraining.traditional",
                ringHue: 0.08
            ),
            ChallengeGoal(
                id: UUID(),
                challengeId: pastId,
                name: "Beers",
                unit: "beers",
                perPersonTarget: 2,
                lockedTarget: 8,
                requiresAge21: true,
                sortOrder: 2,
                symbolName: "mug.fill",
                ringHue: 0.12
            )
        ]
        archived = [
            ArchivedChallenge(
                challenge: past,
                goals: [
                    GoalProgress(goal: pastGoals[0], currentTotal: 12, target: 12),
                    GoalProgress(goal: pastGoals[1], currentTotal: 200, target: 200),
                    GoalProgress(goal: pastGoals[2], currentTotal: 6, target: 8)
                ],
                yourContribution: 54
            )
        ]
    }

    var optInCount: Int { optIns.filter { $0.challengeId == challenge.id }.count }

    func progress(for goal: ChallengeGoal) -> GoalProgress {
        let total = contributions
            .filter { $0.goalId == goal.id && $0.challengeId == challenge.id }
            .reduce(0) { $0 + $1.amount }
        return GoalProgress(goal: goal, currentTotal: total, target: goal.target(optInCount: optInCount))
    }

    func allProgress() -> [GoalProgress] {
        goals.sorted { $0.sortOrder < $1.sortOrder }.map(progress(for:))
    }

    func isOptedIn(userId: UUID) -> Bool {
        optIns.contains { $0.challengeId == challenge.id && $0.userId == userId }
    }

    func optIn(userId: UUID) {
        guard !isOptedIn(userId: userId) else { return }
        guard challenge.status == .recruiting || challenge.status == .draft else { return }
        optIns.append(
            ChallengeOptIn(id: UUID(), challengeId: challenge.id, userId: userId, joinedAt: Date())
        )
    }

    @discardableResult
    func addContribution(goalId: UUID, userId: UUID, amount: Double) -> (Contribution, [CelebrationEvent.Kind]) {
        guard let goal = goals.first(where: { $0.id == goalId }) else {
            fatalError("Unknown goal")
        }
        let before = progress(for: goal)
        let entry = Contribution(
            id: UUID(),
            challengeId: challenge.id,
            goalId: goalId,
            userId: userId,
            amount: amount,
            createdAt: Date()
        )
        contributions.insert(entry, at: 0)
        let after = progress(for: goal)
        var events: [CelebrationEvent.Kind] = []
        if !before.isClosed && after.isClosed {
            events.append(.ring(goalName: goal.name))
        }
        if markCompleteIfNeeded() {
            events.append(.allClear)
        }
        return (entry, events)
    }

    func updateContribution(id: UUID, amount: Double, userId: UUID) throws {
        guard let index = contributions.firstIndex(where: { $0.id == id }) else {
            throw ContributionError.notFound
        }
        guard contributions[index].userId == userId else {
            throw ContributionError.notOwner
        }
        guard contributions[index].isEditable else {
            throw ContributionError.notEditable
        }
        contributions[index].amount = amount
    }

    func lockChallenge() {
        let count = optInCount
        for i in goals.indices {
            goals[i].lockedTarget = goals[i].perPersonTarget * Double(count)
        }
        challenge.status = .locked
    }

    func markLive() {
        if challenge.status == .recruiting {
            lockChallenge()
        }
        challenge.status = .live
        challenge.liveAt = Date()
    }

    @discardableResult
    func markCompleteIfNeeded() -> Bool {
        let allClosed = allProgress().allSatisfy(\.isClosed)
        if allClosed && challenge.status == .live {
            challenge.status = .complete
            return true
        }
        return false
    }

    func sendMessage(userId: UUID, title: String, body: String) {
        let trimmedBody = body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedBody.isEmpty else { return }
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        messages.insert(
            ChatMessage(
                id: UUID(),
                challengeId: challenge.id,
                userId: userId,
                title: trimmedTitle.isEmpty ? nil : trimmedTitle,
                body: trimmedBody,
                createdAt: Date(),
                likeCount: 0,
                commentCount: 0,
                viewCount: 1
            ),
            at: 0
        )
    }

    func upsertGoal(_ goal: ChallengeGoal) {
        if let idx = goals.firstIndex(where: { $0.id == goal.id }) {
            goals[idx] = goal
        } else {
            goals.append(goal)
        }
        goals.sort { $0.sortOrder < $1.sortOrder }
    }

    func removeGoal(id: UUID) {
        goals.removeAll { $0.id == id }
    }

    func updateChallengeTitle(_ title: String) {
        challenge.title = title
    }

    func publishRecruiting() {
        challenge.status = .recruiting
    }

    func personalTotal(userId: UUID, challengeId: UUID? = nil) -> Double {
        let cid = challengeId ?? challenge.id
        return contributions
            .filter { $0.userId == userId && $0.challengeId == cid }
            .reduce(0) { $0 + $1.amount }
    }

    func challengesParticipated(userId: UUID) -> Int {
        let current = isOptedIn(userId: userId) ? 1 : 0
        return current + archived.count
    }

    func weeklyOptInStreak(userId: UUID) -> Int {
        // Preview: pretend a tidy streak for the seeded user.
        if userId == previewUserId { return 4 }
        return isOptedIn(userId: userId) ? 1 : 0
    }

    func attributionPercent(userId: UUID) -> Double {
        let yours = personalTotal(userId: userId)
        let total = contributions
            .filter { $0.challengeId == challenge.id }
            .reduce(0) { $0 + $1.amount }
        guard total > 0 else { return 0 }
        return (yours / total) * 100
    }

    func displayName(for userId: UUID) -> String {
        profilesById[userId]?.resolvedName ?? "Anonymous"
    }

    func recentFeed(limit: Int = 8) -> [(Contribution, String, ChallengeGoal)] {
        contributions.prefix(limit).compactMap { entry in
            guard let goal = goals.first(where: { $0.id == entry.goalId }) else { return nil }
            return (entry, displayName(for: entry.userId), goal)
        }
    }
}
