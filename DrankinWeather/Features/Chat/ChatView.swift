import SwiftUI

struct ChatView: View {
    @Environment(AppModel.self) private var app
    @State private var showComposer = false
    @State private var draftTitle = ""
    @State private var draftBody = ""

    private var posts: [ChatMessage] {
        app.store.messages.sorted(by: { $0.createdAt > $1.createdAt })
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                ScrollView(showsIndicators: false) {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(posts) { message in
                            discussionPost(message)
                            Divider().overlay(DWTheme.glassStroke)
                        }
                    }
                    .padding(.bottom, 96)
                }

                Button {
                    draftTitle = ""
                    draftBody = ""
                    showComposer = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(DWTheme.ember, in: Circle())
                        .shadow(color: DWTheme.ember.opacity(0.45), radius: 14, y: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 18)
            }
            .background(DWTheme.bg.ignoresSafeArea())
            .navigationTitle("Community")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(DWTheme.bg, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showComposer) {
                composerSheet
            }
        }
    }

    private func discussionPost(_ message: ChatMessage) -> some View {
        let name = app.store.displayName(for: message.userId)
        let mine = message.userId == app.session.profile.id

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                Circle()
                    .fill(mine ? DWTheme.ember.opacity(0.4) : DWTheme.cyan.opacity(0.28))
                    .frame(width: 40, height: 40)
                    .overlay {
                        Text(String(name.prefix(1)).uppercased())
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(DWTheme.ink)
                    }

                HStack(spacing: 6) {
                    Text(name)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(DWTheme.ink)
                    Text("·")
                        .foregroundStyle(DWTheme.faint)
                    Text(message.createdAt, style: .relative)
                        .font(.caption)
                        .foregroundStyle(DWTheme.muted)
                }

                Spacer()

                Image(systemName: "ellipsis")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(DWTheme.faint)
            }

            Text(message.displayTitle)
                .font(.headline.weight(.bold))
                .foregroundStyle(DWTheme.ink)

            Text(message.body)
                .font(.body)
                .foregroundStyle(DWTheme.ink.opacity(0.92))
                .lineLimit(4)

            HStack(spacing: 18) {
                labelStat(system: "bubble.right", value: message.commentCount)
                labelStat(system: "heart", value: message.likeCount)
                labelStat(system: "chart.bar", value: message.viewCount)
                Spacer()
            }
            .foregroundStyle(DWTheme.muted)
            .padding(.top, 2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
    }

    private func labelStat(system: String, value: Int) -> some View {
        HStack(spacing: 5) {
            Image(systemName: system)
                .font(.caption)
            Text("\(value)")
                .font(.caption.weight(.semibold))
        }
    }

    private var composerSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                TextField("Title", text: $draftTitle)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(DWTheme.ink)
                    .padding(14)
                    .background(DWTheme.bgElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                TextField("What’s on your mind?", text: $draftBody, axis: .vertical)
                    .font(.body)
                    .foregroundStyle(DWTheme.ink)
                    .lineLimit(5...12)
                    .padding(14)
                    .frame(minHeight: 140, alignment: .topLeading)
                    .background(DWTheme.bgElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                Spacer()
            }
            .padding(20)
            .background(DWTheme.bg.ignoresSafeArea())
            .navigationTitle("New post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showComposer = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        app.store.sendMessage(
                            userId: app.session.profile.id,
                            title: draftTitle,
                            body: draftBody
                        )
                        showComposer = false
                    }
                    .fontWeight(.semibold)
                    .disabled(draftBody.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .toolbarBackground(DWTheme.bgElevated, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
    }
}
