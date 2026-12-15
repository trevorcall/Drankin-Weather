import SwiftUI

struct LogContributionSheet: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss

    let goal: ChallengeGoal
    @State private var amountText = "10"
    @State private var errorText: String?
    @FocusState private var amountFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 14) {
                    Circle()
                        .fill(DWTheme.ringColor(hue: goal.ringHue).opacity(0.22))
                        .frame(width: 52, height: 52)
                        .overlay {
                            Image(systemName: goal.symbolName)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(DWTheme.ringColor(hue: goal.ringHue))
                        }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(goal.name)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(DWTheme.ink)
                        Text("Unit: \(goal.unit)")
                            .font(.subheadline)
                            .foregroundStyle(DWTheme.muted)
                    }
                    Spacer()
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("AMOUNT")
                        .font(.caption2.weight(.bold))
                        .tracking(0.8)
                        .foregroundStyle(DWTheme.muted)
                    TextField("0", text: $amountText)
                        .keyboardType(.decimalPad)
                        .focused($amountFocused)
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundStyle(DWTheme.ink)
                        .padding(16)
                        .background(DWTheme.bgElevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(DWTheme.glassStroke, lineWidth: 1)
                        }
                    Text("Smart default is ready — tweak and submit. You can edit for 30 minutes.")
                        .font(.footnote)
                        .foregroundStyle(DWTheme.faint)
                }

                if let errorText {
                    Text(errorText)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(DWTheme.ember)
                }

                Spacer(minLength: 0)

                Button(action: submit) {
                    Text("Log \(goal.unit)")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(DWTheme.ember, in: Capsule())
                        .shadow(color: DWTheme.ember.opacity(0.4), radius: 14, y: 4)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(DWTheme.bg.ignoresSafeArea())
            .navigationTitle("Add \(goal.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DWTheme.bgElevated, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(DWTheme.cyan)
                }
            }
            .onAppear {
                amountText = defaultAmount
                amountFocused = true
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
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
