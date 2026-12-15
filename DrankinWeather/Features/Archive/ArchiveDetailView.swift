import SwiftUI

struct ArchiveDetailView: View {
    @Environment(AppModel.self) private var app
    let item: ArchivedChallenge

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(item.challenge.title)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(DWTheme.ink)
                        Text("Challenge summary")
                            .font(.caption.weight(.semibold))
                            .tracking(0.6)
                            .foregroundStyle(DWTheme.muted)
                        Text(summaryCopy)
                            .font(.subheadline)
                            .foregroundStyle(DWTheme.muted)
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Your contribution")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(DWTheme.ink)
                        Text("\(Int(item.yourContribution)) total units logged")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(DWTheme.cyan)
                        Text("Across \(closedCount) of \(item.goals.count) rings closed by the crew.")
                            .font(.footnote)
                            .foregroundStyle(DWTheme.faint)
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Reps by category")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(DWTheme.ink)

                        ForEach(item.goals) { goal in
                            HStack(alignment: .center, spacing: 12) {
                                Circle()
                                    .fill(DWTheme.ringColor(hue: goal.goal.ringHue).opacity(0.22))
                                    .frame(width: 40, height: 40)
                                    .overlay {
                                        Image(systemName: goal.goal.symbolName)
                                            .foregroundStyle(DWTheme.ringColor(hue: goal.goal.ringHue))
                                    }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(goal.goal.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(DWTheme.ink)
                                    Text("\(Int(goal.currentTotal)) / \(Int(goal.target)) \(goal.goal.unit)")
                                        .font(.caption)
                                        .foregroundStyle(DWTheme.muted)
                                }

                                Spacer()

                                Text(goal.isClosed ? "Closed" : "\(Int(goal.fraction * 100))%")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(goal.isClosed ? DWTheme.pine : DWTheme.gold)
                            }

                            if goal.id != item.goals.last?.id {
                                Divider().overlay(DWTheme.glassStroke)
                            }
                        }
                    }
                }
            }
            .padding(20)
            .padding(.bottom, 28)
        }
        .background(DWTheme.boardBackground)
        .navigationTitle("Week summary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(DWTheme.bg, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private var closedCount: Int {
        item.goals.filter(\.isClosed).count
    }

    private var summaryCopy: String {
        let closed = closedCount
        let total = item.goals.count
        if closed == total {
            return "The crew cleared every ring. Your share helped close the board."
        }
        return "\(closed) of \(total) rings closed. Here’s how the week shook out."
    }
}
