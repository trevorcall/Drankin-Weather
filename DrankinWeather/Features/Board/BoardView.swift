import SwiftUI

struct BoardView: View {
    @Environment(AppModel.self) private var app
    var onLog: (ChallengeGoal) -> Void

    @State private var showCategoryPicker = false
    @State private var pendingLogGoal: ChallengeGoal?

    private var store: MockChallengeStore { app.store }
    private var progress: [GoalProgress] { store.allProgress() }
    private var userId: UUID { app.session.profile.id }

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
                    .padding(.bottom, 168)
                }

                VStack(spacing: 10) {
                    personalTracker
                    ctaBar
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }
            .background(DWTheme.boardBackground)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showCategoryPicker, onDismiss: presentPendingLog) {
                CategoryBreakdownView { goal in
                    pendingLogGoal = goal
                    showCategoryPicker = false
                }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .preferredColorScheme(.dark)
            }
        }
    }

    private func presentPendingLog() {
        guard let pendingLogGoal else { return }
        let goal = pendingLogGoal
        self.pendingLogGoal = nil
        DispatchQueue.main.async {
            onLog(goal)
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

    private var personalTracker: some View {
        let yours = store.personalTotal(userId: userId)
        let share = store.attributionPercent(userId: userId)
        return GlassCard(padding: 12) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(DWTheme.cyan.opacity(0.22))
                        .frame(width: 36, height: 36)
                        .overlay {
                            Image(systemName: "person.fill")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(DWTheme.cyan)
                        }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your week")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(DWTheme.muted)
                        Text("\(Int(yours)) logged")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(DWTheme.ink)
                    }
                    Spacer()
                    Text(String(format: "%.0f%% of crew", share))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(DWTheme.cyan)
                }

                HStack(spacing: 8) {
                    ForEach(progress.prefix(4)) { item in
                        let amount = personalAmount(for: item.goal)
                        Text("\(Int(amount)) \(item.goal.unit)")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(DWTheme.ringColor(hue: item.goal.ringHue))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private func personalAmount(for goal: ChallengeGoal) -> Double {
        store.contributions
            .filter { $0.userId == userId && $0.goalId == goal.id }
            .reduce(0) { $0 + $1.amount }
    }

    private var ctaBar: some View {
        Group {
            if store.challenge.status == .recruiting && !store.isOptedIn(userId: userId) {
                Button {
                    Task { await app.notifications.requestPermissionIfNeeded() }
                    store.optIn(userId: userId)
                    app.showBanner("You’re in. Totals just scaled.")
                } label: {
                    labelPill("Opt in this week")
                }
            } else if store.challenge.status == .live || store.challenge.status == .locked {
                Button {
                    showCategoryPicker = true
                } label: {
                    labelPill("Log reps")
                }
            }
        }
    }

    private func canLog(_ goal: ChallengeGoal) -> Bool {
        guard store.challenge.status == .live else { return false }
        guard store.isOptedIn(userId: userId) else { return false }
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
