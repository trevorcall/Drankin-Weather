import SwiftUI

struct LivePulseCard: View {
    @Environment(AppModel.self) private var app
    var limit: Int = 4

    private var feed: [(Contribution, String, ChallengeGoal)] {
        app.store.recentFeed(limit: limit)
    }

    var body: some View {
        GlassCard(padding: 14) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Live pulse")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(DWTheme.ink)
                    Spacer()
                    Text("Latest logs")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(DWTheme.faint)
                }

                if feed.isEmpty {
                    Text("No logs yet — first reps show up here.")
                        .font(.footnote)
                        .foregroundStyle(DWTheme.muted)
                } else {
                    ForEach(feed, id: \.0.id) { entry, name, goal in
                        HStack(spacing: 10) {
                            Circle()
                                .fill(DWTheme.ringColor(hue: goal.ringHue).opacity(0.22))
                                .frame(width: 32, height: 32)
                                .overlay {
                                    Image(systemName: goal.symbolName)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(DWTheme.ringColor(hue: goal.ringHue))
                                }

                            VStack(alignment: .leading, spacing: 1) {
                                Text("\(name) +\(format(entry.amount)) \(goal.unit)")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(DWTheme.ink)
                                    .lineLimit(1)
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
    }

    private func format(_ value: Double) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.0f", value)
    }
}
