import SwiftUI
import UIKit

// MARK: - Invites

/// Pets your number has been invited to. During onboarding, joining opens "Meet <pet>" over
/// everything; later (from Me) it opens inside the sheet this sits in.
struct InvitesView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.onboardingSwipeBack) private var swipeBack
    /// Closes the sheet this sits in, once a joined pet has been met. Nil during onboarding.
    var onFinish: (() -> Void)? = nil

    @State private var joining: PetID?
    @State private var met: PetID?

    var body: some View {
        OnboardingPage(title: Text(store.invites.isEmpty ? "Waiting for an invite" : "You're invited!"),
                       subtitle: Text(store.invites.isEmpty ? emptyDetail : "Join to see the routine and start helping."),
                       // In a sheet from the app, Close takes Back's place.
                       back: onFinish == nil ? .pop : .none,
                       scrolls: true) {
            ForEach(store.invites) { invite in
                inviteCard(invite)
            }
        }
        .animation(.marlowMoveOrFade, value: store.invites)
        // Meeting a pet just joined is past going back.
        .onChange(of: met) { _, met in swipeBack?.innerBlocked = met != nil }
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
        return "Ask the owner to invite \(number) from their pet's profile in Marlow. It'll show up here."
    }

    private func inviteCard(_ invite: Invite) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                PetAvatar(photoPath: invite.photoPath, species: invite.species,
                          color: Pet.palette[Pet.paletteIndex(invite.color, id: invite.petID)], size: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text(invite.petName).font(.marlow(.title3))
                    Text(inviteDetail(invite))
                        .font(.marlowSecondary(.callout))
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
        let role = "\(who) invited you as \(invite.role == .owner ? "a co-owner" : "a pet sitter")"
        guard let start = invite.startsOn, let end = invite.endsOn else { return role }
        return "\(role), \(Stay(start: start, end: end).summary)"
    }

    private func join(_ invite: Invite) {
        joining = invite.petID
        Task {
            if await store.accept(invite) {
                Haptics.play(.marlowPrimary)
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
    let petID: PetID
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var onFinish: () -> Void

    @State private var page = 0
    @State private var drag: CGFloat = 0
    /// True while the drag is far enough to flip; the haptic fires as it turns on.
    @State private var pastThreshold = false

    private enum Page { case intro, routine, important, emergency }

    private var pet: Pet { store.pets.first { $0.id == petID } ?? store.pet }

    /// The cards worth showing: the routine, important and emergency ones only when there's
    /// something on them.
    private var pages: [Page] {
        var pages: [Page] = [.intro]
        if !store.routine(of: pet, on: pet.today).isEmpty { pages.append(.routine) }
        if !pet.mustNotEat.isEmpty || !pet.medical.isEmpty { pages.append(.important) }
        if !pet.vetClinic.isEmpty || !pet.vetPhone.isEmpty || pet.vetPermission != nil { pages.append(.emergency) }
        return pages
    }

    private var pageCount: Int { pages.count }
    private let threshold: CGFloat = 90
    private let flip = Animation.spring(duration: 0.4, bounce: 0)

    var body: some View {
        // The invite in this prototype always points at the sample pet.
        let pet = pet

        VStack(spacing: 0) {
            // An invisible copy of every card sets the stack's height to the tallest one;
            // the real cards are laid over it.
            ZStack {
                ForEach(0..<pageCount, id: \.self) { cardContent($0, pet: pet) }
            }
            .environment(\.meetCardMeasuring, true)
            .hidden()
            .accessibilityHidden(true)
            .overlay {
                ZStack {
                    // Only the cards near the top of the stack are drawn.
                    ForEach(max(page - 1, 0)..<min(page + 3, pageCount), id: \.self) { index in
                        card(index, pet: pet)
                            .zIndex(Double(pageCount - index))
                    }
                }
            }
            // The two cards peeking below add 28pt. Keep that room inside the layout (rather than
            // nudging the stack with an offset) so the peeking cards never slide under the button.
            .padding(.bottom, 28)
            .padding(.horizontal, 32)
            .padding(.vertical, 12)
            .frame(maxHeight: .infinity)

            HStack(spacing: 12) {
                backButton
                PrimaryButton(title: page == pageCount - 1 ? "Done" : "Next") {
                    if page < pageCount - 1 {
                        withAnimation(flip) { page += 1 }
                    } else {
                        onFinish()
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .background(Color.pageBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                // You've already joined by now, so closing just moves on.
                Button(role: .close) { onFinish() }
            }
            ToolbarItem(placement: .principal) {
                Text("Meet \(pet.name)").font(.marlow(.body, .semibold))
            }
        }
        .marlowFeedback(trigger: pastThreshold) { _, crossed in crossed ? .marlowSelect : nil }
    }

    /// Back one card. Stays in place on the first card, disabled and dimmed, so the Next button never
    /// changes width.
    private var backButton: some View {
        Button {
            withAnimation(flip) { page -= 1 }
        } label: {
            Text("Back")
                .font(.marlow(.title3))
                // An explicit color would otherwise hide the disabled dimming.
                .foregroundStyle(page == 0 ? Color.textTertiary : Color.controlInk)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .buttonStyle(.glass)
        .controlSize(.large)
        .disabled(page == 0)
        .accessibilityLabel("Previous card")
    }

    /// Where this card sits in the stack, e.g. "2/5".
    private func progressPill(_ index: Int) -> some View {
        Text("\(index + 1)/\(pageCount)")
            .font(.marlow(.footnote, .semibold))
            .monospacedDigit()
            .foregroundStyle(Color.textSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Color.fieldFill, in: Capsule())
            .padding(16)
            .accessibilityLabel("Card \(index + 1) of \(pageCount)")
    }

    // MARK: Stack

    @ViewBuilder
    private func card(_ index: Int, pet: Pet) -> some View {
        let isTop = index == page
        let isGone = index < page
        // As the top card is dragged away, the cards beneath rise toward its place, so the next
        // card is already settling in when the flip lands.
        let progress = min(abs(drag) / threshold, 1)
        let depth = max(CGFloat(index - page) - (isTop || isGone ? 0 : progress), 0)

        cardContent(index, pet: pet)
        .overlay(alignment: .bottomTrailing) { progressPill(index) }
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
        .simultaneousGesture(isTop ? dragGesture : nil)
        .accessibilityAction(named: "Previous card") {
            guard page > 0 else { return }
            withAnimation(flip) { page -= 1 }
        }
    }

    @ViewBuilder
    private func cardContent(_ index: Int, pet: Pet) -> some View {
        switch pages[index] {
        case .intro: introCard(pet)
        case .routine: routineCard(pet)
        case .important: mustKnowCard(pet)
        case .emergency: emergencyCard(pet)
        }
    }

    /// Swipe left for the next card, right to go back one.
    private var dragGesture: some Gesture {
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
        MeetCard(title: "This is \(pet.name)!", color: .marlowOrangeShade, symbol: "paw") {
            // A 4:3 photo across the card's full width.
            Color.clear
                .frame(maxWidth: .infinity)
                .aspectRatio(4 / 3, contentMode: .fit)
                .overlay {
                    StoredPhoto(path: pet.photoPath) {
                        pet.avatarColor
                            .overlay {
                                Image(pet.species.symbol)
                                    .font(.system(size: 64, weight: .semibold))
                                    .foregroundStyle(.white)
                            }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .accessibilityLabel("Photo of \(pet.name)")
                .padding(.vertical, 4)
            Text(introText(pet))
                .font(.marlow(.body))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// The basics as a sentence or two, then every About note's details in the same paragraph.
    private func introText(_ pet: Pet) -> String {
        let kind = pet.breed.isEmpty ? pet.species.label.lowercased() : pet.breed
        let article = kind.first.map { "aeiouAEIOU".contains($0) } == true ? "an" : "a"
        let years = pet.ageYears == 1 ? "1 year" : "\(pet.ageYears) years"
        let size = pet.size == .extraLarge ? "extra large" : pet.size.label.lowercased()
        var sentences = ["They're \(article) \(kind).", "They're \(years) old and \(size) sized."]
        for note in pet.notes {
            var body = note.body.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !body.isEmpty else { continue }
            if let last = body.last, !".!?".contains(last) { body += "." }
            sentences.append(body)
        }
        return sentences.joined(separator: " ")
    }

    private func routineCard(_ pet: Pet) -> some View {
        let routine = store.routine(of: pet, on: pet.today)
        return MeetCard(title: "Here's the routine", color: MarlowPalette.blue, symbol: "clock") {
            ForEach(routine.prefix(7)) { task in
                HStack(spacing: 14) {
                    IconTile(kind: task.kind, size: 44)
                    Text(task.title).font(.marlow(.body, .semibold)).lineLimit(1)
                    Spacer(minLength: 4)
                    Text(task.timeString).font(.marlowSecondary(.body)).foregroundStyle(Color.textSecondary)
                }
            }
            if routine.count > 7 {
                Text("and \(routine.count - 7) more")
                    .font(.marlowSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }

    private func mustKnowCard(_ pet: Pet) -> some View {
        MeetCard(title: "The most important stuff", color: MarlowPalette.purple, symbol: "star") {
            if !pet.mustNotEat.isEmpty {
                KeyValueRow(symbol: "skull", label: "Never feed me", value: pet.mustNotEat.joined(separator: ", "))
            }
            if !pet.medical.isEmpty {
                KeyValueRow(symbol: "first-aid", label: "Medical notes", value: pet.medical)
            }
        }
    }

    private func emergencyCard(_ pet: Pet) -> some View {
        MeetCard(title: "If something's wrong", color: MarlowPalette.red, symbol: "siren") {
            if let permission = pet.vetPermission {
                KeyValueRow(symbol: permission.symbol, label: "Vet visits", value: permission.label)
            }
            if !pet.vetClinic.isEmpty {
                KeyValueRow(symbol: "cross-box", label: "Vet", value: pet.vetClinic)
            }
            if !pet.vetPhone.isEmpty {
                KeyValueRow(symbol: "phone", label: "Vet phone", value: pet.vetPhone, copyable: true)
            }
            if !pet.vetAddress.isEmpty {
                KeyValueRow(symbol: "map-pin", label: "Address", value: pet.vetAddress, copyable: true)
            }
            if !pet.medical.isEmpty {
                KeyValueRow(symbol: "pill", label: "Medical notes", value: pet.medical)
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
    /// The title band's color. Dark enough for white bold text.
    let color: Color
    /// A big icon tucked into the band's trailing corner.
    let symbol: String
    @ViewBuilder var content: Content
    @Environment(\.meetCardMeasuring) private var measuring

    private static var cornerRadius: CGFloat { 32 }
    /// How far the title band sits in from the card's edges.
    private static var bandInset: CGFloat { 10 }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous)
        let stack = VStack(alignment: .leading, spacing: 0) {
            titleBand
                .padding(Self.bandInset)
            VStack(alignment: .leading, spacing: 14) { content }
                .padding(.horizontal, 22)
                .padding(.top, 8)
                // Room at the bottom for the progress pill in the corner.
                .padding(.bottom, 62)
        }
        .frame(maxWidth: .infinity, alignment: .leading)

        if measuring {
            stack
        } else {
            chrome(stack, shape: shape)
        }
    }

    /// The title in white on a colored band, its corners concentric with the card's.
    private var titleBand: some View {
        let band = RoundedRectangle(cornerRadius: Self.cornerRadius - Self.bandInset, style: .continuous)
        return Text(title)
            .marlowFont(.title)
            .foregroundStyle(.white)
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, 14)
            .padding(.vertical, 18)
            .padding(.trailing, 56)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(alignment: .trailing) {
                Image(symbol)
                    .font(.system(size: 64, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.22))
                    .rotationEffect(.degrees(-14))
                    .offset(x: 10, y: 8)
                    .accessibilityHidden(true)
            }
            .background(color)
            .clipShape(band)
    }

    /// Scrolls only if the card is taller than the space left on screen.
    private func chrome(_ stack: some View, shape: RoundedRectangle) -> some View {
        ScrollView { stack }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.surface)
        .clipShape(shape)
        // The same lifted look as the Activity task cards.
        .layeredShadow(shape)
    }
}
