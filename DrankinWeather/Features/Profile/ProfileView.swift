import SwiftUI

struct ProfileView: View {
    @Environment(AppModel.self) private var app
    @State private var showEditProfile = false
    @State private var editingContribution: Contribution?

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    identityCard
                    statsGrid
                    recentLogs
                }
                .padding(20)
                .padding(.bottom, 24)
            }
            .background(DWTheme.boardBackground)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(DWTheme.bg, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showEditProfile = true
                    } label: {
                        Image(systemName: "pencil")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(DWTheme.cyan)
                    }
                    .accessibilityLabel("Edit profile")
                }
            }
            .sheet(isPresented: $showEditProfile) {
                EditProfileSheet()
            }
            .sheet(item: $editingContribution) { entry in
                EditContributionSheet(contribution: entry)
            }
        }
    }

    private var identityCard: some View {
        GlassCard {
            HStack(spacing: 14) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [DWTheme.ember, DWTheme.gold],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 64, height: 64)
                    .overlay {
                        Text(String(app.session.profile.resolvedName.prefix(1)).uppercased())
                            .font(.title.weight(.bold))
                            .foregroundStyle(.white)
                    }
                VStack(alignment: .leading, spacing: 4) {
                    Text(app.session.profile.resolvedName)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(DWTheme.ink)
                    Text(app.session.profile.canLogAlcohol
                         ? "Alcohol goals unlocked"
                         : "Under 21 — beers stay locked")
                        .font(.caption)
                        .foregroundStyle(DWTheme.muted)
                    Text("Age \(app.session.profile.age)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(DWTheme.faint)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            statTile("Streak", "\(app.store.weeklyOptInStreak(userId: app.session.profile.id)) wk", DWTheme.gold)
            statTile("Challenges", "\(app.store.challengesParticipated(userId: app.session.profile.id))", DWTheme.cyan)
            statTile(
                "Attribution",
                String(format: "%.0f%%", app.store.attributionPercent(userId: app.session.profile.id)),
                DWTheme.ember
            )
            statTile(
                "Logged",
                "\(Int(app.store.personalTotal(userId: app.session.profile.id)))",
                DWTheme.pine
            )
        }
    }

    private func statTile(_ label: String, _ value: String, _ accent: Color) -> some View {
        GlassCard(padding: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text(label.uppercased())
                    .font(.caption2.weight(.bold))
                    .tracking(0.6)
                    .foregroundStyle(DWTheme.muted)
                Text(value)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(accent)
            }
        }
    }

    private var recentLogs: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Your recent logs")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(DWTheme.ink)

                ForEach(myContributions) { entry in
                    if let goal = app.store.goals.first(where: { $0.id == entry.goalId }) {
                        Button {
                            if entry.isEditable { editingContribution = entry }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(Int(entry.amount)) \(goal.unit) · \(goal.name)")
                                        .foregroundStyle(DWTheme.ink)
                                    Text(entry.isEditable ? "Editable for a bit" : "Locked in")
                                        .font(.caption)
                                        .foregroundStyle(DWTheme.muted)
                                }
                                Spacer()
                                if entry.isEditable {
                                    Image(systemName: "pencil")
                                        .foregroundStyle(DWTheme.cyan)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var myContributions: [Contribution] {
        app.store.contributions.filter { $0.userId == app.session.profile.id }
    }
}

private struct EditProfileSheet: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var usernameDraft = ""
    @State private var ageDraft = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("USERNAME")
                        .font(.caption2.weight(.bold))
                        .tracking(0.7)
                        .foregroundStyle(DWTheme.muted)
                    TextField(
                        app.session.profile.isAnonymous ? "Claim a username" : "Username",
                        text: $usernameDraft
                    )
                    .textFieldStyle(.plain)
                    .padding(14)
                    .background(DWTheme.bgElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .foregroundStyle(DWTheme.ink)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("AGE")
                        .font(.caption2.weight(.bold))
                        .tracking(0.7)
                        .foregroundStyle(DWTheme.muted)
                    TextField("Age", text: $ageDraft)
                        .keyboardType(.numberPad)
                        .padding(14)
                        .background(DWTheme.bgElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(DWTheme.ink)
                }

                Spacer()
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(DWTheme.bg.ignoresSafeArea())
            .navigationTitle("Edit profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        app.session.setDisplayName(usernameDraft)
                        if let age = Int(ageDraft) { app.session.setAge(age) }
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .toolbarBackground(DWTheme.bgElevated, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                usernameDraft = app.session.profile.displayName ?? ""
                ageDraft = String(app.session.profile.age)
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium])
    }
}

private struct EditContributionSheet: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let contribution: Contribution
    @State private var amountText = ""
    @State private var errorText: String?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("AMOUNT")
                    .font(.caption2.weight(.bold))
                    .tracking(0.7)
                    .foregroundStyle(DWTheme.muted)
                TextField("Amount", text: $amountText)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(DWTheme.ink)
                    .padding(14)
                    .background(DWTheme.bgElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                if let errorText {
                    Text(errorText).foregroundStyle(DWTheme.ember)
                }
                Spacer()
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(DWTheme.bg.ignoresSafeArea())
            .navigationTitle("Edit log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let amount = Double(amountText), amount > 0 else {
                            errorText = "Enter a positive number."
                            return
                        }
                        do {
                            try app.store.updateContribution(
                                id: contribution.id,
                                amount: amount,
                                userId: app.session.profile.id
                            )
                            dismiss()
                        } catch {
                            errorText = error.localizedDescription
                        }
                    }
                }
            }
            .toolbarBackground(DWTheme.bgElevated, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear { amountText = String(Int(contribution.amount)) }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium])
    }
}
