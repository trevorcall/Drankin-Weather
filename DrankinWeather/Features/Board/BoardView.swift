import SwiftUI

struct BoardView: View {
    @Environment(AppModel.self) private var app
    var onLog: (ChallengeGoal) -> Void

    private var store: MockChallengeStore { app.store }
    private var progress: [GoalProgress] { store.allProgress() }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    ringGrid
                    livePulse
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .background(DWTheme.boardBackground)
            .navigationTitle("Drankin Weather")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if store.challenge.status == .live || store.challenge.status == .locked {
                        Button {
                            if let first = progress.first(where: { !$0.isClosed })?.goal
                                ?? progress.first?.goal {
                                onLog(first)
                            }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                                .foregroundStyle(DWTheme.ember)
                        }
                        .accessibilityLabel("Log contribution")
                    }
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                StatusChip(status: store.challenge.status)
                Text("\(store.optInCount) opted in")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DWTheme.muted)
            }

            Text(store.challenge.title)
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(DWTheme.ink)

            Text(headerSubtitle)
                .font(.subheadline)
                .foregroundStyle(DWTheme.muted)

            if store.challenge.status == .recruiting && !store.isOptedIn(userId: app.session.profile.id) {
                Button {
                    Task { await app.notifications.requestPermissionIfNeeded() }
                    store.optIn(userId: app.session.profile.id)
                    app.showBanner("You’re in. Totals just scaled.")
                } label: {
                    Text("Opt in this week")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(DWTheme.ember)
            }
        }
        .padding(18)
        .background(DWTheme.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.white.opacity(0.7), lineWidth: 1)
        )
    }

    private var headerSubtitle: String {
        switch store.challenge.status {
        case .recruiting:
            return "Targets scale with opt-ins. Lock hits Friday night."
        case .locked:
            return "Numbers are frozen. Saturday: close every ring."
        case .live:
            return "Log what you did. Rings update for the whole crew."
        case .complete:
            return "Board cleared. Archive it and flex the stats."
        case .draft:
            return "Admin is still cooking this week’s menu."
        }
    }

    private var ringGrid: some View {
        let columns = [GridItem(.flexible()), GridItem(.flexible())]
        return LazyVGrid(columns: columns, spacing: 22) {
            ForEach(progress) { item in
                Button {
                    guard canLog(item.goal) else { return }
                    onLog(item.goal)
                } label: {
                    CompletionRing(progress: item)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
                .disabled(!canLog(item.goal))
            }
        }
    }

    private var livePulse: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Live pulse")
                .font(.title3.weight(.bold))
                .foregroundStyle(DWTheme.ink)

            ForEach(store.recentFeed(), id: \.0.id) { entry, name, goal in
                HStack(spacing: 12) {
                    Circle()
                        .fill(DWTheme.ringColor(hue: goal.ringHue).opacity(0.25))
                        .frame(width: 36, height: 36)
                        .overlay {
                            Image(systemName: goal.symbolName)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(DWTheme.ringColor(hue: goal.ringHue))
                        }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(name) +\(format(entry.amount)) \(goal.unit)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(DWTheme.ink)
                        Text(goal.name)
                            .font(.caption)
                            .foregroundStyle(DWTheme.muted)
                    }
                    Spacer()
                    Text(entry.createdAt, style: .time)
                        .font(.caption2)
                        .foregroundStyle(DWTheme.muted)
                }
                .padding(.vertical, 4)
            }
        }
        .padding(18)
        .background(DWTheme.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func canLog(_ goal: ChallengeGoal) -> Bool {
        guard store.challenge.status == .live else { return false }
        guard store.isOptedIn(userId: app.session.profile.id) else { return false }
        if goal.requiresAge21 && !app.session.profile.canLogAlcohol { return false }
        return true
    }

    private func format(_ value: Double) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.0f", value)
    }
}
