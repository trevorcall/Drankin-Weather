import SwiftUI

struct AdminDashboardView: View {
    @Environment(AppModel.self) private var app
    @State private var titleDraft = ""
    @State private var newGoalName = ""
    @State private var newGoalUnit = "reps"
    @State private var newPerPerson = "25"
    @State private var newRequires21 = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    weekCard
                    lifecycleCard
                    goalsCard
                    projectedCard
                }
                .padding(20)
            }
            .background(DWTheme.boardBackground)
            .navigationTitle("Admin")
            .toolbarBackground(DWTheme.bg, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear { titleDraft = app.store.challenge.title }
        }
    }

    private var weekCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionLabel("This week")
                TextField("Challenge title", text: $titleDraft)
                    .padding(12)
                    .background(DWTheme.bgElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .foregroundStyle(DWTheme.ink)
                Button("Save title") {
                    app.store.updateChallengeTitle(titleDraft)
                    app.showBanner("Title updated")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DWTheme.cyan)

                adminRow("Status", app.store.challenge.status.label, DWTheme.cyan)
                adminRow("Opt-ins", "\(app.store.optInCount)", DWTheme.gold)
                adminRow("Invite", app.store.challenge.inviteCode, DWTheme.ember)
            }
        }
    }

    private var lifecycleCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                sectionLabel("Lifecycle")
                lifecycleButton("Publish recruiting (Thu)", DWTheme.cyan) {
                    app.store.publishRecruiting()
                    app.notifications.notifyOptInAsk(title: app.store.challenge.title)
                    app.showBanner("Recruiting is open")
                }
                lifecycleButton("Lock now (Fri night)", DWTheme.gold) {
                    app.store.lockChallenge()
                    app.notifications.notifyChallengeLocked(title: app.store.challenge.title)
                    app.showBanner("Targets locked")
                }
                lifecycleButton("Mark live (Saturday)", DWTheme.ember) {
                    app.store.markLive()
                    app.showBanner("Board is live")
                }
            }
        }
    }

    private var goalsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionLabel("Goals")
                ForEach(app.store.goals) { goal in
                    HStack {
                        Circle()
                            .fill(DWTheme.ringColor(hue: goal.ringHue).opacity(0.25))
                            .frame(width: 32, height: 32)
                            .overlay {
                                Image(systemName: goal.symbolName)
                                    .font(.caption)
                                    .foregroundStyle(DWTheme.ringColor(hue: goal.ringHue))
                            }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(goal.name).font(.subheadline.weight(.semibold)).foregroundStyle(DWTheme.ink)
                            Text("\(Int(goal.perPersonTarget)) \(goal.unit)/person → \(Int(goal.target(optInCount: app.store.optInCount)))")
                                .font(.caption)
                                .foregroundStyle(DWTheme.muted)
                        }
                        Spacer()
                        Button(role: .destructive) {
                            app.store.removeGoal(id: goal.id)
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(DWTheme.ember)
                        }
                    }
                }

                TextField("Goal name", text: $newGoalName)
                    .padding(10)
                    .background(DWTheme.bgElevated, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .foregroundStyle(DWTheme.ink)
                HStack {
                    TextField("Unit", text: $newGoalUnit)
                    TextField("Per person", text: $newPerPerson)
                        .keyboardType(.decimalPad)
                }
                .padding(10)
                .background(DWTheme.bgElevated, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .foregroundStyle(DWTheme.ink)

                Toggle("Requires age 21", isOn: $newRequires21)
                    .tint(DWTheme.ember)
                    .foregroundStyle(DWTheme.ink)

                Button("Add goal") { addGoal() }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(DWTheme.cyan)
            }
        }
    }

    private var projectedCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                sectionLabel("Projected board")
                ForEach(app.store.allProgress()) { item in
                    HStack {
                        Text(item.goal.name).foregroundStyle(DWTheme.ink)
                        Spacer()
                        Text("\(Int(item.currentTotal))/\(Int(item.target))")
                            .monospacedDigit()
                            .foregroundStyle(DWTheme.muted)
                    }
                    .font(.subheadline)
                }
            }
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.caption2.weight(.bold))
            .tracking(0.8)
            .foregroundStyle(DWTheme.muted)
    }

    private func adminRow(_ label: String, _ value: String, _ accent: Color) -> some View {
        HStack {
            Text(label).foregroundStyle(DWTheme.muted)
            Spacer()
            Text(value).foregroundStyle(accent).fontWeight(.semibold)
        }
        .font(.subheadline)
    }

    private func lifecycleButton(_ title: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(color.opacity(0.85), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func addGoal() {
        guard let per = Double(newPerPerson), per > 0, !newGoalName.isEmpty else { return }
        let goal = ChallengeGoal(
            id: UUID(),
            challengeId: app.store.challenge.id,
            name: newGoalName,
            unit: newGoalUnit,
            perPersonTarget: per,
            lockedTarget: app.store.challenge.status == .recruiting || app.store.challenge.status == .draft
                ? nil
                : per * Double(app.store.optInCount),
            requiresAge21: newRequires21,
            sortOrder: (app.store.goals.map(\.sortOrder).max() ?? -1) + 1,
            symbolName: newRequires21 ? "mug.fill" : "flame.fill",
            ringHue: Double.random(in: 0...1)
        )
        app.store.upsertGoal(goal)
        newGoalName = ""
        newPerPerson = "25"
        newRequires21 = false
    }
}
