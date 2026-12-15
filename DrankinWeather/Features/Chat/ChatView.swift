import SwiftUI

struct ChatView: View {
    @Environment(AppModel.self) private var app
    @State private var draft = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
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
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(1...4)

                    Button {
                        app.store.sendMessage(userId: app.session.profile.id, body: draft)
                        draft = ""
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .foregroundStyle(.white)
                            .padding(10)
                            .background(DWTheme.ember, in: Circle())
                    }
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(12)
                .background(.ultraThinMaterial)
            }
            .background(DWTheme.boardBackground)
            .navigationTitle("Crew chat")
        }
    }

    private func messageRow(_ message: ChatMessage) -> some View {
        let name = app.store.displayName(for: message.userId)
        let mine = message.userId == app.session.profile.id

        return HStack {
            if mine { Spacer(minLength: 40) }
            VStack(alignment: mine ? .trailing : .leading, spacing: 4) {
                Text(name)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(DWTheme.muted)
                Text(message.body)
                    .font(.body)
                    .foregroundStyle(DWTheme.ink)
                    .padding(12)
                    .background(
                        mine ? DWTheme.sun.opacity(0.35) : Color.white.opacity(0.8),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                    )
            }
            if !mine { Spacer(minLength: 40) }
        }
    }
}
