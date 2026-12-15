import SwiftUI

struct ChatView: View {
    @Environment(AppModel.self) private var app
    @State private var draft = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            ForEach(app.store.messages.sorted(by: { $0.createdAt < $1.createdAt })) { message in
                                messageRow(message)
                                    .id(message.id)
                            }
                        }
                        .padding(16)
                    }
                    .onChange(of: app.store.messages.count) { _, _ in
                        if let last = app.store.messages.sorted(by: { $0.createdAt < $1.createdAt }).last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }

                HStack(spacing: 10) {
                    TextField("Banter, meetup, nonsense…", text: $draft, axis: .vertical)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background(DWTheme.bgElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(DWTheme.ink)
                        .lineLimit(1...4)

                    Button {
                        app.store.sendMessage(userId: app.session.profile.id, body: draft)
                        draft = ""
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(DWTheme.ember, in: Circle())
                            .shadow(color: DWTheme.ember.opacity(0.4), radius: 10)
                    }
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(12)
                .background(DWTheme.bg.opacity(0.92))
            }
            .background(DWTheme.boardBackground)
            .navigationTitle("Crew chat")
            .toolbarBackground(DWTheme.bg, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func messageRow(_ message: ChatMessage) -> some View {
        let name = app.store.displayName(for: message.userId)
        let mine = message.userId == app.session.profile.id

        return GlassCard(padding: 12) {
            HStack(alignment: .top, spacing: 10) {
                Circle()
                    .fill(mine ? DWTheme.ember.opacity(0.35) : DWTheme.cyan.opacity(0.25))
                    .frame(width: 36, height: 36)
                    .overlay {
                        Text(String(name.prefix(1)).uppercased())
                            .font(.caption.weight(.bold))
                            .foregroundStyle(DWTheme.ink)
                    }
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(name)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(DWTheme.ink)
                        Text(message.createdAt, style: .time)
                            .font(.caption2)
                            .foregroundStyle(DWTheme.faint)
                    }
                    Text(message.body)
                        .font(.body)
                        .foregroundStyle(DWTheme.ink)
                }
            }
        }
    }
}
