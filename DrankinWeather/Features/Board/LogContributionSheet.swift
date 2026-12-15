import SwiftUI

struct LogContributionSheet: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss

    let goal: ChallengeGoal
    @State private var amountText = "10"
    @State private var errorText: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Goal", value: goal.name)
                    LabeledContent("Unit", value: goal.unit)
                    TextField("Amount", text: $amountText)
                        .keyboardType(.decimalPad)
                } header: {
                    Text("Log it")
                } footer: {
                    Text("Smart default is ready — tweak and submit. You can edit for 30 minutes.")
                }

                if let errorText {
                    Text(errorText)
                        .foregroundStyle(DWTheme.ember)
                }
            }
            .scrollContentBackground(.hidden)
            .background(DWTheme.bg)
            .navigationTitle("Add \(goal.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DWTheme.bgElevated, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Log") { submit() }
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                amountText = defaultAmount
            }
        }
        .presentationDetents([.medium])
    }

    private var defaultAmount: String {
        let last = app.store.contributions
            .first { $0.userId == app.session.profile.id && $0.goalId == goal.id }?
            .amount
        if let last { return String(Int(last)) }
        return goal.requiresAge21 ? "1" : "10"
    }

    private func submit() {
        errorText = nil
        if goal.requiresAge21 && !app.session.profile.canLogAlcohol {
            errorText = ContributionError.underageAlcohol.localizedDescription
            return
        }
        guard let amount = Double(amountText), amount > 0 else {
            errorText = "Enter a positive number."
            return
        }

        Task { await app.notifications.requestPermissionIfNeeded() }

        let result = app.store.addContribution(
            goalId: goal.id,
            userId: app.session.profile.id,
            amount: amount
        )

        for kind in result.1 {
            switch kind {
            case .ring(let name):
                app.notifications.notifyRingClosed(goalName: name)
                app.triggerCelebration(
                    CelebrationEvent(
                        kind: .ring(goalName: name),
                        title: "\(name) ring closed",
                        subtitle: "The crew filled it. Keep hunting the rest."
                    )
                )
            case .allClear:
                app.notifications.notifyAllClear()
                app.triggerCelebration(
                    CelebrationEvent(
                        kind: .allClear,
                        title: "All rings closed",
                        subtitle: "Group win. Beers are officially earned."
                    )
                )
            }
        }

        if result.1.isEmpty {
            app.showBanner("+\(Int(amount)) \(goal.unit) logged")
        }
        dismiss()
    }
}
