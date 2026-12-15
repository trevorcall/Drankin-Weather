import SwiftUI

struct BoardView: View {
    @Environment(AppModel.self) private var app
    var onLog: (ChallengeGoal) -> Void

    private var store: MockChallengeStore { app.store }
    private var progress: [GoalProgress] { store.allProgress() }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        topBar
                        HeroCrewRing(progressList: progress)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 4)
                        categoryList
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 100)
                }

                ctaBar
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
            }
            .background(DWTheme.boardBackground)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var topBar: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Drankin")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(DWTheme.ink)
                Text(store.challenge.title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(DWTheme.muted)
                    .lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                StatusChip(status: store.challenge.status)
                Text("\(store.optInCount) opted in")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(DWTheme.faint)
            }
        }
    }

    private var categoryList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("What’s left")
                .font(.caption.weight(.semibold))
                .tracking(0.6)
                .foregroundStyle(DWTheme.muted)
                .textCase(.uppercase)

            ForEach(progress) { item in
                Button {
                    guard canLog(item.goal) else { return }
                    onLog(item.goal)
                } label: {
                    CategoryProgressBar(progress: item)
                }
                .buttonStyle(.plain)
                .disabled(!canLog(item.goal))
                .opacity(canLog(item.goal) || item.isClosed ? 1 : 0.55)
            }
        }
    }

    private var ctaBar: some View {
        Group {
            if store.challenge.status == .recruiting && !store.isOptedIn(userId: app.session.profile.id) {
                Button {
                    Task { await app.notifications.requestPermissionIfNeeded() }
                    store.optIn(userId: app.session.profile.id)
                    app.showBanner("You’re in. Totals just scaled.")
                } label: {
                    labelPill("Opt in this week")
                }
            } else if store.challenge.status == .live || store.challenge.status == .locked {
                Button {
                    if let goal = firstLoggableGoal {
                        onLog(goal)
                    }
                } label: {
                    labelPill("Log reps")
                }
                .disabled(firstLoggableGoal == nil)
                .opacity(firstLoggableGoal == nil ? 0.55 : 1)
            }
        }
    }

    private var firstLoggableGoal: ChallengeGoal? {
        progress.first { canLog($0.goal) }?.goal
    }

    private func canLog(_ goal: ChallengeGoal) -> Bool {
        guard store.challenge.status == .live else { return false }
        guard store.isOptedIn(userId: app.session.profile.id) else { return false }
        if goal.requiresAge21 && !app.session.profile.canLogAlcohol { return false }
        return true
    }

    private func labelPill(_ title: String) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.headline.weight(.semibold))
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [DWTheme.ember, DWTheme.ember.opacity(0.75)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .shadow(color: DWTheme.ember.opacity(0.45), radius: 18, y: 6)
        }
    }
}
