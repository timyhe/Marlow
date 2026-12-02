import SwiftUI
import UIKit

// MARK: - Invites

/// Pets your number has been invited to. During onboarding, joining opens "Meet <pet>" over
/// everything; later (from Me) it opens inside the sheet this sits in.
struct InvitesView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    /// Closes the sheet this sits in, once a joined pet has been met. Nil during onboarding.
    var onFinish: (() -> Void)? = nil

    @State private var joining: PetID?
    @State private var met: PetID?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(store.invites.isEmpty ? "Waiting for an invite" : "You're invited!")
                        .boubaFont(.largeTitle)
                    Text(store.invites.isEmpty ? emptyDetail : "Join to see the routine and start helping.")
                        .font(.boubaSecondary(.body))
                        .foregroundStyle(Color.textSecondary)
                }

                ForEach(store.invites) { invite in
                    inviteCard(invite)
                }
            }
            .padding(24)
            .animation(.snappy, value: store.invites)
        }
        .background(OnboardingBackground())
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: Binding(get: { met != nil }, set: { if !$0 { met = nil } })) {
            if let met {
                MeetThePetView(petID: met, onFinish: { onFinish?() })
                    .navigationBarBackButtonHidden()
            }
        }
        // Invites arrive live, but a pull also checks.
        .refreshable { await store.reload() }
    }

    private var emptyDetail: String {
        let number = store.me?.phone?.formatted ?? "your number"
        return "Ask the owner to invite \(number) from their pet's profile in Bouba. It'll show up here."
    }

    private func inviteCard(_ invite: Invite) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                PetAvatar(photoPath: invite.photoPath, species: invite.species,
                          color: Pet.palette[Int(invite.petID.rawValue.uuid.0) % Pet.palette.count], size: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text(invite.petName).font(.bouba(.title3))
                    Text(inviteDetail(invite))
                        .font(.boubaSecondary(.callout))
                        .foregroundStyle(Color.textSecondary)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                Button("Decline") {
                    Task { await store.decline(invite) }
                }
                .buttonStyle(CardButtonStyle())
                .disabled(joining != nil)
                Button {
                    join(invite)
                } label: {
                    if joining == invite.petID {
                        ProgressView().controlSize(.small)
                    } else {
                        Text("Join")
                    }
                }
                .buttonStyle(CardButtonStyle(isProminent: true))
                .disabled(joining != nil)
            }
        }
        .card(padding: 16)
    }

    private func inviteDetail(_ invite: Invite) -> String {
        let who = invite.invitedByName.isEmpty ? "The owner" : invite.invitedByName
        return "\(who) invited you as \(invite.role == .owner ? "a co-owner" : "a pet sitter")"
    }

    private func join(_ invite: Invite) {
        joining = invite.petID
        Task {
            if await store.accept(invite) {
                Haptics.play(.boubaPrimary)
                if store.finishedOnboarding {
                    met = invite.petID
                } else {
                    store.meetPetID = invite.petID
                }
            }
            joining = nil
        }
    }
}

// MARK: - Meet the pet (a stack of cards new caretakers flip through)

struct MeetThePetView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let petID: PetID
    /// Called on "Start caring" or close. You've already joined by now, so both just move on.
    var onFinish: () -> Void

    @State private var page = 0
    @State private var drag: CGFloat = 0
    /// True while the drag is far enough to flip; the haptic fires as it turns on.
    @State private var pastThreshold = false

    private let threshold: CGFloat = 90
    private let flip = Animation.spring(duration: 0.4, bounce: 0)

    private enum Page { case intro, routine, important, emergency }

    /// The cards worth showing: the routine and emergency ones only when there's something on them.
    private func pages(_ pet: Pet) -> [Page] {
        var pages: [Page] = [.intro]
        if !store.routine(of: pet, on: pet.today).isEmpty { pages.append(.routine) }
        if !pet.mustNotEat.isEmpty || !pet.medical.isEmpty || pet.notes.count > 1 { pages.append(.important) }
        if !pet.vetClinic.isEmpty || !pet.vetPhone.isEmpty { pages.append(.emergency) }
        return pages
    }

    var body: some View {
        let pet = store.pets.first { $0.id == petID } ?? store.pet
        let pages = pages(pet)
        let pageCount = pages.count

        VStack(spacing: 0) {
            // An invisible copy of every card sets the stack's height to the tallest one;
            // the real cards are laid over it.
            ZStack {
                ForEach(0..<pageCount, id: \.self) { cardContent(pages[$0], pet: pet) }
            }
            .environment(\.meetCardMeasuring, true)
            .hidden()
            .accessibilityHidden(true)
            .overlay {
                ZStack {
                    // Only the cards near the top of the stack are drawn.
                    ForEach(max(page - 1, 0)..<min(page + 3, pageCount), id: \.self) { index in
                        card(index, kind: pages[index], pageCount: pageCount, pet: pet)
                            .zIndex(Double(pageCount - index))
                    }
                }
            }
            .padding(.horizontal, 32)
            // The two cards peeking below add 28pt; lift by half so the whole stack sits centered.
            .offset(y: -14)
            .frame(maxHeight: .infinity)

            PrimaryButton(title: page == pageCount - 1 ? "Start caring for \(pet.name)" : "Next") {
                if page < pageCount - 1 {
                    withAnimation(flip) { page += 1 }
                } else {
                    onFinish()
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .background(OnboardingBackground())
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(role: .close) { onFinish() }
            }
            ToolbarItem(placement: .principal) {
                Text("Meet \(pet.name)").font(.bouba(.body, .semibold))
            }
        }
        .boubaFeedback(trigger: pastThreshold) { _, crossed in crossed ? .boubaSelect : nil }
    }

    // MARK: Stack

    @ViewBuilder
    private func card(_ index: Int, kind: Page, pageCount: Int, pet: Pet) -> some View {
        let depth = CGFloat(index - page)
        let isTop = index == page
        let isGone = index < page

        cardContent(kind, pet: pet)
        // Cards underneath sit a little smaller and peek out below the top one.
        .scaleEffect(isGone || isTop ? 1 : 1 - 0.05 * depth, anchor: .bottom)
        .offset(y: isGone || isTop ? 0 : 14 * depth)
        .opacity(depth > 2 ? 0 : 1)
        // The top card follows the finger; flipped cards wait off to the left.
        .offset(x: isTop ? drag : (isGone && !reduceMotion ? -600 : 0))
        .rotationEffect(.degrees(isTop ? Double(drag / 22) : (isGone && !reduceMotion ? -18 : 0)), anchor: .bottom)
        .opacity(isGone ? 0 : 1)
        .allowsHitTesting(isTop)
        .accessibilityHidden(!isTop)
        .simultaneousGesture(isTop ? dragGesture(pageCount: pageCount) : nil)
        .accessibilityAction(named: "Previous card") {
            guard page > 0 else { return }
            withAnimation(flip) { page -= 1 }
        }
    }

    @ViewBuilder
    private func cardContent(_ page: Page, pet: Pet) -> some View {
        switch page {
        case .intro: introCard(pet)
        case .routine: routineCard(pet)
        case .important: mustKnowCard(pet)
        case .emergency: emergencyCard(pet)
        }
    }

    /// Swipe left for the next card, right to go back one.
    private func dragGesture(pageCount: Int) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard abs(value.translation.width) > abs(value.translation.height) || drag != 0 else { return }
                let dx = value.translation.width
                let canGo = dx < 0 ? page < pageCount - 1 : page > 0
                // Rubber-band when there's nothing to flip to.
                drag = canGo ? dx : dx * 0.25
                pastThreshold = canGo && abs(dx) > threshold
            }
            .onEnded { value in
                let dx = value.predictedEndTranslation.width
                withAnimation(flip) {
                    if pastThreshold || (abs(dx) > threshold * 2 && abs(drag) > threshold / 2) {
                        if dx < 0, page < pageCount - 1 { page += 1 }
                        else if dx > 0, page > 0 { page -= 1 }
                    }
                    drag = 0
                }
                pastThreshold = false
            }
    }

    // MARK: Cards

    private func introCard(_ pet: Pet) -> some View {
        MeetCard(title: "Hi, I'm \(pet.name)!") {
            PetAvatar(pet: pet, size: 120)
                .padding(.vertical, 4)
            Text(pet.subtitle)
                .font(.bouba(.body, .semibold))
            if let personality = pet.notes.first {
                Text(personality.body)
                    .font(.boubaSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }

    private func routineCard(_ pet: Pet) -> some View {
        let routine = store.routine(of: pet, on: pet.today)
        return MeetCard(title: "Here's my routine") {
            ForEach(routine.prefix(7)) { task in
                HStack(spacing: 12) {
                    IconTile(kind: task.kind, size: 32)
                    Text(task.title).font(.bouba(.subhead, .semibold)).lineLimit(1)
                    Spacer(minLength: 4)
                    Text(task.timeString).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                }
            }
            if routine.count > 7 {
                Text("and \(routine.count - 7) more")
                    .font(.boubaSecondary(.subhead))
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }

    private func mustKnowCard(_ pet: Pet) -> some View {
        MeetCard(title: "The important stuff") {
            if !pet.mustNotEat.isEmpty {
                Text("Never feed me").font(.bouba(.subhead, .semibold))
                FlowLayout {
                    ForEach(pet.mustNotEat, id: \.self) { Tag(text: $0, color: .dangerText, symbol: "xmark") }
                }
            }
            if !pet.medical.isEmpty {
                KeyValueRow(symbol: "heart.text.square.fill", label: "Medical notes", value: pet.medical)
            }
            ForEach(Array(pet.notes.dropFirst().enumerated()), id: \.offset) { _, note in
                KeyValueRow(symbol: "info.circle.fill", label: note.title, value: note.body)
            }
        }
    }

    private func emergencyCard(_ pet: Pet) -> some View {
        MeetCard(title: "If something's wrong") {
            if !pet.vetClinic.isEmpty {
                KeyValueRow(symbol: "stethoscope", label: "Vet", value: pet.vetClinic)
            }
            if !pet.vetPhone.isEmpty {
                KeyValueRow(symbol: "phone.fill", label: "Vet phone", value: pet.vetPhone, copyable: true)
            }
            if !pet.vetAddress.isEmpty {
                KeyValueRow(symbol: "mappin.and.ellipse", label: "Address", value: pet.vetAddress, copyable: true)
            }
        }
    }
}

extension EnvironmentValues {
    /// Set on the invisible copy of the stack that only measures card heights.
    @Entry var meetCardMeasuring = false
}

private struct MeetCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    @Environment(\.meetCardMeasuring) private var measuring

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 32, style: .continuous)
        let stack = VStack(alignment: .leading, spacing: 14) {
            Text(title).boubaFont(.title)
            content
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)

        if measuring {
            stack
        } else {
            chrome(stack, shape: shape)
        }
    }

    /// Scrolls only if the card is taller than the space left on screen.
    private func chrome(_ stack: some View, shape: RoundedRectangle) -> some View {
        ScrollView { stack }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .clipShape(shape)
        .cardOutline(shape)
    }
}
