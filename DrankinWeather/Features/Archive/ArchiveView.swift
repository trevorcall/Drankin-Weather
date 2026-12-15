import SwiftUI

struct ArchiveView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(app.store.archived) { item in
                        NavigationLink {
                            ArchiveDetailView(item: item)
                        } label: {
                            GlassCard {
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text(item.challenge.title)
                                            .font(.headline.weight(.bold))
                                            .foregroundStyle(DWTheme.ink)
                                            .multilineTextAlignment(.leading)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(DWTheme.faint)
                                    }
                                    Text("You put in \(Int(item.yourContribution)) units · \(item.goals.filter(\.isClosed).count)/\(item.goals.count) rings closed")
                                        .font(.subheadline)
                                        .foregroundStyle(DWTheme.muted)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                        }
                        .buttonStyle(.plain)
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
