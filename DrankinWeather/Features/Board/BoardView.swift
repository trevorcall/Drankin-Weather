import SwiftUI

struct BoardView: View {
    @Environment(AppModel.self) private var app
    var onLog: (ChallengeGoal) -> Void

    @State private var showCategories = false
    @State private var pendingLogGoal: ChallengeGoal?

    private var store: MockChallengeStore { app.store }
    private var progress: [GoalProgress] { store.allProgress() }
    private var hasAnyProgress: Bool { progress.contains { $0.currentTotal > 0 } }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        topBar
                        hero
                        metricsRow
                        livePulse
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
            .sheet(isPresented: $showCategories, onDismiss: presentPendingLog) {
                CategoryBreakdownView { goal in
                    pendingLogGoal = goal
                    showCategories = false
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
        // Defer so the categories sheet fully tears down before the log sheet presents.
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

    private var hero: some View {
        Button {
            showCategories = true
        } label: {
            VStack(spacing: 14) {
                HeroCrewRing(progressList: progress)
                HStack(spacing: 6) {
                    Text("View categories")
                        .font(.subheadline.weight(.semibold))
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                }
                .foregroundStyle(DWTheme.cyan)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }

    private var metricsRow: some View {
        GlassCard(padding: 14) {
            HStack(spacing: 0) {
                if !hasAnyProgress {
                    MetricPill(label: "Crew", value: "\(store.optInCount)", accent: DWTheme.cyan)
                    MetricPill(label: "Targets", value: "Locked", accent: DWTheme.gold)
                    MetricPill(label: "Logged", value: "0", accent: DWTheme.muted)
                } else {
                    MetricPill(
                        label: "Closed",
                        value: "\(progress.filter(\.isClosed).count)/\(progress.count)",
                        accent: DWTheme.pine
                    )
                    MetricPill(
                        label: "Closest",
                        value: closestLeftLabel,
                        accent: DWTheme.gold
                    )
                    MetricPill(
                        label: "You",
                        value: String(format: "%.0f%%", store.attributionPercent(userId: app.session.profile.id)),
                        accent: DWTheme.cyan
                    )
                }
            }
        }
    }

    private var closestLeftLabel: String {
        let open = progress.filter { !$0.isClosed }.sorted { $0.remaining < $1.remaining }
        guard let first = open.first else { return "—" }
        return "\(Int(first.remaining))"
    }

    private var livePulse: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Live pulse")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(DWTheme.ink)

                ForEach(store.recentFeed(limit: 5), id: \.0.id) { entry, name, goal in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(DWTheme.ringColor(hue: goal.ringHue).opacity(0.22))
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
                            .foregroundStyle(DWTheme.faint)
                    }
                }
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
                    showCategories = true
                } label: {
                    labelPill("Log reps")
                }
            }
        }
    }

    private func labelPill(_ title: String) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.headline.weight(.semibold))
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.35), radius: 0, y: 1)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background {
            ZStack {
                // Depth drop under the pill
                Capsule()
                    .fill(Color(red: 0.45, green: 0.12, blue: 0.05))
                    .offset(y: 4)
                    .blur(radius: 0.5)

                // Body: top-lit vertical gradient for a raised face
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 1.0, green: 0.58, blue: 0.40),
                                DWTheme.ember,
                                Color(red: 0.72, green: 0.22, blue: 0.10)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                // Specular rim along the top edge
                Capsule()
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.55),
                                Color.white.opacity(0.08),
                                Color.black.opacity(0.25)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1.2
                    )
            }
            .shadow(color: Color.black.opacity(0.45), radius: 10, y: 8)
            .shadow(color: DWTheme.ember.opacity(0.55), radius: 16, y: 6)
        }
    }

    private func format(_ value: Double) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.0f", value)
    }
}
