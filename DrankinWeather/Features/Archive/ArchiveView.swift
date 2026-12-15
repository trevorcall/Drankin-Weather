import SwiftUI

struct ArchiveView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(app.store.archived) { item in
                        GlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(item.challenge.title)
                                        .font(.headline.weight(.bold))
                                        .foregroundStyle(DWTheme.ink)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(DWTheme.faint)
                                }
                                Text("You put in \(Int(item.yourContribution)) units")
                                    .font(.subheadline)
                                    .foregroundStyle(DWTheme.muted)

                                ForEach(item.goals) { goal in
                                    HStack {
                                        Image(systemName: goal.goal.symbolName)
                                            .foregroundStyle(DWTheme.ringColor(hue: goal.goal.ringHue))
                                        Text(goal.goal.name)
                                            .foregroundStyle(DWTheme.ink)
                                        Spacer()
                                        Text(goal.isClosed ? "Closed" : "\(Int(goal.fraction * 100))%")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(goal.isClosed ? DWTheme.pine : DWTheme.muted)
                                    }
                                    .font(.subheadline)
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(DWTheme.boardBackground)
            .navigationTitle("Archive")
            .toolbarBackground(DWTheme.bg, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
