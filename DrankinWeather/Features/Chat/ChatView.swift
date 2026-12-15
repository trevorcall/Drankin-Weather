import SwiftUI

struct ChatView: View {
    @Environment(AppModel.self) private var app
    @State private var showComposer = false
    @State private var draftBody = ""

    private var posts: [ChatMessage] {
        app.store.messages.sorted(by: { $0.createdAt > $1.createdAt })
    }

    /// Tick every second while any post is under a minute old; otherwise once a minute.
    private var timelineCadence: TimeInterval {
        guard let newest = posts.map(\.createdAt).max() else { return 60 }
        return Date().timeIntervalSince(newest) < 60 ? 1 : 60
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    LivePulseCard()
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 8)

                    TimelineView(.periodic(from: .now, by: timelineCadence)) { context in
                        ScrollView(showsIndicators: false) {
                            LazyVStack(alignment: .leading, spacing: 0) {
                                ForEach(posts) { message in
                                    discussionPost(message, now: context.date)
                                    Divider().overlay(DWTheme.glassStroke)
                                }
                            }
                            .padding(.bottom, 96)
                        }
                    }
                }

                Button {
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
            .background(DWTheme.bg)
            .navigationTitle("Community")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DWTheme.bg, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showComposer) {
                composerSheet
            }
        }
    }

    private func discussionPost(_ message: ChatMessage, now: Date) -> some View {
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
                    Text(Self.relativeAge(from: message.createdAt, to: now))
                        .font(.caption)
                        .foregroundStyle(DWTheme.muted)
                        .monospacedDigit()
                }

                Spacer()

                Image(systemName: "ellipsis")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(DWTheme.faint)
            }

            Text(message.body)
                .font(.body)
                .foregroundStyle(DWTheme.ink.opacity(0.92))
                .lineLimit(6)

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
                TextField("What’s on your mind?", text: $draftBody, axis: .vertical)
                    .font(.body)
                    .foregroundStyle(DWTheme.ink)
                    .lineLimit(5...12)
                    .padding(14)
                    .frame(minHeight: 160, alignment: .topLeading)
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
                            title: "",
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

    /// Seconds only under 1 minute; then whole minutes / hours / days (no second flicker).
    static func relativeAge(from date: Date, to now: Date) -> String {
        let seconds = max(0, Int(now.timeIntervalSince(date)))
        if seconds < 60 {
            return "\(max(seconds, 1))s"
        }
        let minutes = seconds / 60
        if minutes < 60 {
            return "\(minutes)m"
        }
        let hours = minutes / 60
        if hours < 24 {
            return "\(hours)h"
        }
        let days = hours / 24
        return "\(days)d"
    }
}
