import SwiftUI

struct CategoryBreakdownView: View {
    @Environment(AppModel.self) private var app
    var onSelect: (ChallengeGoal) -> Void
    @Environment(\.dismiss) private var dismiss

    private var progress: [GoalProgress] { app.store.allProgress() }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 14) {
                        ForEach(progress) { item in
                            Button {
                                onSelect(item.goal)
                                dismiss()
                            } label: {
                                CategoryRing(progress: item)
                                    .padding(12)
                                    .background {
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .fill(DWTheme.glass)
                                    }
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .strokeBorder(DWTheme.glassStroke, lineWidth: 1)
                                    }
                            }
                            .buttonStyle(.plain)
                            .disabled(!canLog(item.goal))
                            .opacity(canLog(item.goal) || item.isClosed ? 1 : 0.55)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Tap a category to log")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(DWTheme.ink)
                    Text("Closed rings stay on the board as proof. Open ones are waiting on the crew.")
                        .font(.footnote)
                        .foregroundStyle(DWTheme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)

                Spacer(minLength: 0)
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
    }

    private func canLog(_ goal: ChallengeGoal) -> Bool {
        guard app.store.challenge.status == .live else { return false }
        guard app.store.isOptedIn(userId: app.session.profile.id) else { return false }
        if goal.requiresAge21 && !app.session.profile.canLogAlcohol { return false }
        return true
    }
}
