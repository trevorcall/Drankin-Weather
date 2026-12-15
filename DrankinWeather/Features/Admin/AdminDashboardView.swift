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
            List {
                Section("This week") {
                    TextField("Challenge title", text: $titleDraft)
                    Button("Save title") {
                        app.store.updateChallengeTitle(titleDraft)
                        app.showBanner("Title updated")
                    }
                    LabeledContent("Status", value: app.store.challenge.status.label)
                    LabeledContent("Opt-ins", value: "\(app.store.optInCount)")
                    LabeledContent("Invite code", value: app.store.challenge.inviteCode)
                }

                Section("Lifecycle") {
                    Button("Publish recruiting (Thu)") {
                        app.store.publishRecruiting()
                        app.notifications.notifyOptInAsk(title: app.store.challenge.title)
                        app.showBanner("Recruiting is open")
                    }
                    Button("Lock now (Fri night)") {
                        app.store.lockChallenge()
                        app.notifications.notifyChallengeLocked(title: app.store.challenge.title)
                        app.showBanner("Targets locked")
                    }
                    Button("Mark live (Saturday)") {
                        app.store.markLive()
                        app.showBanner("Board is live")
                    }
                }

                Section("Goals (per person → scales with opt-ins)") {
                    ForEach(app.store.goals) { goal in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(goal.name).font(.headline)
                            Text("\(Int(goal.perPersonTarget)) \(goal.unit)/person → target \(Int(goal.target(optInCount: app.store.optInCount)))")
                                .font(.caption)
                                .foregroundStyle(DWTheme.muted)
                            if goal.requiresAge21 {
                                Text("21+ only")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(DWTheme.ember)
                            }
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                app.store.removeGoal(id: goal.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }

                    TextField("Goal name", text: $newGoalName)
                    TextField("Unit", text: $newGoalUnit)
                    TextField("Per-person target", text: $newPerPerson)
                        .keyboardType(.decimalPad)
                    Toggle("Requires age 21 (alcohol)", isOn: $newRequires21)
                    Button("Add goal") { addGoal() }
                }

                Section("Projected board") {
                    ForEach(app.store.allProgress()) { item in
                        HStack {
                            Text(item.goal.name)
                            Spacer()
                            Text("\(Int(item.currentTotal))/\(Int(item.target))")
                                .monospacedDigit()
                                .foregroundStyle(DWTheme.muted)
                        }
                    }
                }
            }
            .navigationTitle("Admin")
            .onAppear { titleDraft = app.store.challenge.title }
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
