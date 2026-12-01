import SwiftUI

struct MeView: View {
    @Environment(AppStore.self) private var store
    @State private var showJoin = false
    @State private var remindTasks = true
    @State private var notifyCompletions = true
    @State private var notifyPhotos = true

    var body: some View {
        @Bindable var store = store

        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    PageTitle("Me")

                    // Profile: the same flat outlined card as the Pet page's namecard.
                    HStack(spacing: 14) {
                        InitialsAvatar(name: store.currentUserName, color: store.isOwner ? .boubaOrange : .purple, size: 58)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.currentUserName).font(.bouba(.title2))
                            Text(store.isOwner ? "Owner · \(store.pets.count) pets" : "Pet sitter for \(store.pets[0].name)")
                                .font(.boubaSecondary(.body))
                                .foregroundStyle(Color.textSecondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .card(padding: 20)

                    section("Prototype") {
                        VStack(alignment: .leading, spacing: 12) {
                            SegmentedPicker(selection: $store.role, options: [
                                ("Owner (Brian)", Role.owner),
                                ("Caretaker (Andrew)", Role.caretaker),
                            ])
                            .onChange(of: store.role) { _, role in
                                if role == .caretaker { store.selectedPetID = store.pets[0].id }
                            }
                            Text("Switch perspectives to see what owners and caretakers each get. Completing tasks as Andrew sends Brian notifications.")
                                .font(.boubaSecondary(.footnote))
                                .foregroundStyle(Color.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    section("Notifications") {
                        Toggle("Task reminders", isOn: $remindTasks)
                        Hairline()
                        Toggle("When tasks are completed", isOn: $notifyCompletions)
                        Hairline()
                        Toggle("Photo updates", isOn: $notifyPhotos)
                    }
                    .tint(Color.toggleTint)
                    .font(.bouba(.callout, .semibold))

                    section("Pets") {
                        ForEach(store.isOwner ? store.pets : [store.pets[0]]) { pet in
                            Button {
                                store.selectedPetID = pet.id
                            } label: {
                                HStack(spacing: InfoCardMetrics.gap) {
                                    PetAvatar(pet: pet, size: InfoCardMetrics.iconColumn)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(pet.name).font(.bouba(.callout, .semibold))
                                        Text(pet.subtitle).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                                    }
                                    Spacer()
                                    Image("check")
                                        .foregroundStyle(Color.boubaOrange)
                                        .opacity(pet.id == store.selectedPetID ? 1 : 0)
                                        .instantSelection()
                                        .accessibilityHidden(pet.id != store.selectedPetID)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .boubaFeedback(trigger: store.selectedPetID) { _, new in new == pet.id ? .boubaSelect : nil }
                        }
                        Hairline()
                        row("Join a pet with a code", icon: "link") { showJoin = true }
                    }

                    if store.isOwner {
                        section("Plan", footer: "You and co-owners are always free. Temporary sitters are part of Bouba Plus.") {
                            LabeledContent("Bouba Free", value: "1 free sitter left")
                                .font(.bouba(.callout, .semibold))
                            Hairline()
                            row("Refer a friend, get a free sitter", icon: "gift") {}
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        row("Replay onboarding", icon: "replay") {
                            store.hasOnboarded = false
                        }
                        Hairline()
                        row("Sign out", icon: "sign-out", color: .dangerText) {
                            store.role = .owner
                            store.hasOnboarded = false
                        }
                    }
                    .card(padding: 18)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(Color.pageBackground)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showJoin) {
                NavigationStack {
                    JoinInviteView(onFinish: { showJoin = false })
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel", icon: "cross") { showJoin = false }
                            }
                        }
                }
                .solidSheet()
            }
        }
    }

    /// A titled card, matching `InfoCard` on the other screens, with an optional note underneath.
    private func section<Content: View>(_ title: String, footer: String? = nil,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            InfoCard(title: title, content: content)
            if let footer {
                Text(footer)
                    .font(.boubaSecondary(.footnote))
                    .foregroundStyle(Color.textSecondary)
                    .padding(.horizontal, 4)
            }
        }
    }

    /// A tappable row with an icon in the card's icon column.
    private func row(_ title: String, icon: String, color: Color = .primary,
                     action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: InfoCardMetrics.gap) {
                Image(icon)
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: InfoCardMetrics.iconColumn)
                Text(title).font(.bouba(.callout, .semibold))
                Spacer()
            }
            .foregroundStyle(color)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
