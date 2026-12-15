import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app
    @State private var showLogSheet = false
    @State private var logGoal: ChallengeGoal?

    var body: some View {
        @Bindable var app = app

        ZStack {
            TabView(selection: $app.selectedTab) {
                BoardView(
                    onLog: { goal in
                        logGoal = goal
                        showLogSheet = true
                    }
                )
                .tabItem { Label("Board", systemImage: "circle.circle") }
                .tag(AppTab.board)

                ChatView()
                    .tabItem { Label("Chat", systemImage: "bubble.left.and.bubble.right") }
                    .tag(AppTab.chat)

                ProfileView()
                    .tabItem { Label("Profile", systemImage: "person.crop.circle") }
                    .tag(AppTab.profile)

                ArchiveView()
                    .tabItem { Label("Archive", systemImage: "calendar") }
                    .tag(AppTab.archive)

                if app.session.profile.isAdmin {
                    AdminDashboardView()
                        .tabItem { Label("Admin", systemImage: "slider.horizontal.3") }
                        .tag(AppTab.admin)
                }
            }
            .tint(DWTheme.ember)
            .toolbarBackground(DWTheme.bgElevated.opacity(0.94), for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
            .toolbarColorScheme(.dark, for: .tabBar)

            if let banner = app.banner {
                VStack {
                    InAppBanner(text: banner)
                        .padding(.top, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    Spacer()
                }
                .animation(.spring(response: 0.35), value: app.banner)
                .zIndex(2)
            }

            if let celebration = app.celebration {
                CelebrationOverlay(event: celebration) {
                    app.dismissCelebration()
                }
                .zIndex(3)
            }
        }
        .sheet(isPresented: $showLogSheet) {
            if let goal = logGoal {
                LogContributionSheet(goal: goal)
                    .preferredColorScheme(.dark)
            }
        }
        .task {
            LockScheduleService(timezoneIdentifier: app.store.challenge.timezone)
                .evaluate(store: app.store, notifications: app.notifications) { text in
                    app.showBanner(text)
                }
        }
    }
}

private struct InAppBanner: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(DWTheme.bgElevated.opacity(0.95), in: Capsule())
            .overlay(Capsule().strokeBorder(DWTheme.glassStroke, lineWidth: 1))
            .padding(.horizontal, 20)
            .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
    }
}
