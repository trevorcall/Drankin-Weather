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
                    Text("Pick a category to log. Closed ones stay as proof.")
                        .font(.footnote)
                        .foregroundStyle(DWTheme.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 4)

                    ForEach(progress) { item in
                        Button {
                            onSelect(item.goal)
                            dismiss()
                        } label: {
                            CategoryProgressBar(progress: item)
                        }
                        .buttonStyle(.plain)
                        .disabled(!canLog(item.goal))
                        .opacity(canLog(item.goal) ? 1 : 0.55)
                    }
                }
                .padding(20)
                .padding(.bottom, 24)
            }
            .background(DWTheme.boardBackground)
            .navigationTitle("Log reps")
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

    private func canLog(_ goal: ChallengeGoal) -> Bool {
        guard app.store.challenge.status == .live else { return false }
        guard app.store.isOptedIn(userId: app.session.profile.id) else { return false }
        if goal.requiresAge21 && !app.session.profile.canLogAlcohol { return false }
        return true
    }
}
