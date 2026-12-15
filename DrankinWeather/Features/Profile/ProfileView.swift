import SwiftUI

struct ProfileView: View {
    @Environment(AppModel.self) private var app
    @State private var usernameDraft = ""
    @State private var ageDraft = ""
    @State private var editingContribution: Contribution?

    var body: some View {
        NavigationStack {
            List {
                Section("Identity") {
                    LabeledContent("Name", value: app.session.profile.resolvedName)
                    if app.session.profile.isAnonymous {
                        TextField("Claim a username", text: $usernameDraft)
                        Button("Upgrade from Anonymous") {
                            app.session.setDisplayName(usernameDraft)
                            usernameDraft = ""
                        }
                    } else {
                        TextField("Username", text: $usernameDraft)
                        Button("Update username") {
                            app.session.setDisplayName(usernameDraft)
                        }
                    }
                    HStack {
                        Text("Age")
                        Spacer()
                        TextField("Age", text: $ageDraft)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 64)
                    }
                    Button("Save age") {
                        if let age = Int(ageDraft) {
                            app.session.setAge(age)
                        }
                    }
                    Text(app.session.profile.canLogAlcohol
                         ? "Alcohol goals unlocked."
                         : "Under 21 — beer goals stay locked.")
                        .font(.footnote)
                        .foregroundStyle(DWTheme.muted)
                }

                Section("This week’s flex") {
                    stat("Your contribution", "\(Int(app.store.personalTotal(userId: app.session.profile.id))) logged units")
                    stat("Challenges joined", "\(app.store.challengesParticipated(userId: app.session.profile.id))")
                    stat("Weekly opt-in streak", "\(app.store.weeklyOptInStreak(userId: app.session.profile.id)) weeks")
                    stat("Attribution", String(format: "%.0f%% of the board", app.store.attributionPercent(userId: app.session.profile.id)))
                }

                Section("Your recent logs") {
                    ForEach(myContributions) { entry in
                        if let goal = app.store.goals.first(where: { $0.id == entry.goalId }) {
                            Button {
                                if entry.isEditable { editingContribution = entry }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("\(Int(entry.amount)) \(goal.unit) · \(goal.name)")
                                            .foregroundStyle(DWTheme.ink)
                                        Text(entry.isEditable ? "Editable for a bit" : "Locked in")
                                            .font(.caption)
                                            .foregroundStyle(DWTheme.muted)
                                    }
                                    Spacer()
                                    if entry.isEditable {
                                        Image(systemName: "pencil")
                                            .foregroundStyle(DWTheme.sky)
                                    }
                                }
                            }
                        }
                    }
                }

                if SupabaseConfig.isConfigured {
                    Section("Backend") {
                        Text("Supabase keys detected — remote auth can be enabled next.")
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Profile")
            .onAppear {
                usernameDraft = app.session.profile.displayName ?? ""
                ageDraft = String(app.session.profile.age)
            }
            .sheet(item: $editingContribution) { entry in
                EditContributionSheet(contribution: entry)
            }
        }
    }

    private var myContributions: [Contribution] {
        app.store.contributions.filter { $0.userId == app.session.profile.id }
    }

    private func stat(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(DWTheme.muted)
        }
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
            Form {
                TextField("Amount", text: $amountText)
                    .keyboardType(.decimalPad)
                if let errorText {
                    Text(errorText).foregroundStyle(DWTheme.ember)
                }
            }
            .navigationTitle("Edit log")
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
            .onAppear { amountText = String(Int(contribution.amount)) }
        }
        .presentationDetents([.medium])
    }
}
