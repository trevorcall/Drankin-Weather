import SwiftUI

struct CategoryBreakdownView: View {
    @Environment(AppModel.self) private var app
    var onSelect: (ChallengeGoal) -> Void
    @Environment(\.dismiss) private var dismiss

    private var progress: [GoalProgress] { app.store.allProgress() }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    Text("Tap a category to log reps. Closed rings stay as proof.")
                        .font(.footnote)
                        .foregroundStyle(DWTheme.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 4)

                    ForEach(progress) { item in
                        Button {
                            onSelect(item.goal)
                        } label: {
                            categoryRow(item)
                        }
                        .buttonStyle(.plain)
                        .disabled(!canLog(item.goal) && !item.isClosed)
                        .opacity(canLog(item.goal) || item.isClosed ? 1 : 0.5)
                    }
                }
                .padding(20)
                .padding(.bottom, 24)
            }
            .background(DWTheme.boardBackground)
            .navigationTitle("Categories")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(DWTheme.cyan)
                }
            }
            .toolbarBackground(DWTheme.bgElevated, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    private func categoryRow(_ item: GoalProgress) -> some View {
        HStack(spacing: 14) {
            CategoryRing(progress: item, size: 56, lineWidth: 7, showsLabels: false)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.goal.name)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(DWTheme.ink)
                Text(detail(for: item))
                    .font(.subheadline)
                    .foregroundStyle(DWTheme.muted)
            }

            Spacer(minLength: 8)

            if item.isClosed {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(DWTheme.pine)
            } else if canLog(item.goal) {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(DWTheme.ember)
            } else {
                Image(systemName: "lock.fill")
                    .foregroundStyle(DWTheme.faint)
            }
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(DWTheme.glass)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(DWTheme.glassStroke, lineWidth: 1)
        }
    }

    private func detail(for item: GoalProgress) -> String {
        let current = Int(item.currentTotal)
        let target = Int(item.target)
        if item.isClosed {
            return "Closed · \(current)/\(target) \(item.goal.unit)"
        }
        if item.currentTotal <= 0 {
            return "Not started · target \(target) \(item.goal.unit)"
        }
        return "\(current)/\(target) \(item.goal.unit) · \(Int(item.remaining)) left"
    }

    private func canLog(_ goal: ChallengeGoal) -> Bool {
        guard app.store.challenge.status == .live else { return false }
        guard app.store.isOptedIn(userId: app.session.profile.id) else { return false }
        if goal.requiresAge21 && !app.session.profile.canLogAlcohol { return false }
        return true
    }
}
