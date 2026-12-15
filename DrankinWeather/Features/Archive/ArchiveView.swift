import SwiftUI

struct ArchiveView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        NavigationStack {
            List {
                Section("Past Saturdays") {
                    ForEach(app.store.archived) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(item.challenge.title)
                                .font(.headline)
                            Text("You put in \(Int(item.yourContribution)) units")
                                .font(.subheadline)
                                .foregroundStyle(DWTheme.muted)
                            ForEach(item.goals) { goal in
                                HStack {
                                    Image(systemName: goal.goal.symbolName)
                                    Text(goal.goal.name)
                                    Spacer()
                                    Text(goal.isClosed ? "Closed" : "\(Int(goal.fraction * 100))%")
                                        .foregroundStyle(goal.isClosed ? DWTheme.pine : DWTheme.muted)
                                }
                                .font(.caption)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Archive")
        }
    }
}
