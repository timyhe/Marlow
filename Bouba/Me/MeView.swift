import SwiftUI
import PhotosUI

struct MeView: View {
    @Environment(AppStore.self) private var store
    @State private var showInvites = false
    @State private var showEditProfile = false
    @State private var removal: PetRemoval?
    @State private var confirmSignOut = false
    @State private var showEditHome = false

    /// Your photo, with a small gray pencil badge in the corner (matches the pet namecard).
    @ViewBuilder private var profileAvatar: some View {
        if let me = store.me {
            InitialsAvatar(person: me, size: 58)
                .overlay(alignment: .bottomTrailing) {
                    Button { showEditProfile = true } label: {
                        Image("pencil")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.primary)
                            .frame(width: 28, height: 28)
                            .background(Color.fieldFill, in: Circle())
                            .overlay(Circle().strokeBorder(Color(.systemBackground), lineWidth: 3))
                            // A 44pt tap target around the 28pt badge.
                            .frame(width: 44, height: 44)
                            .contentShape(Circle())
                    }
                    .buttonStyle(PressableStyle())
                    .offset(x: 14, y: 12)
                    .accessibilityLabel("Edit your name and photo")
                }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    PageTitle("Me")

                    // Profile: the same card as the Pet page's namecard, with the same pencil badge.
                    HStack(spacing: 14) {
                        profileAvatar
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.me?.displayName ?? "").font(.bouba(.title2)).foregroundStyle(.primary)
                            // MOCK DATA: a number changed in Edit profile shows here, on this phone only.
                            if let phone = (HiddenFeature.phoneChange ? store.mockPhone : nil) ?? store.me?.phone {
                                Text(phone.formatted)
                                    .font(.boubaSecondary(.body))
                                    .foregroundStyle(Color.textSecondary)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .card(padding: 20)

                    InfoCard(title: "Pets") {
                        ForEach(store.pets) { pet in
                            HStack(spacing: InfoCardMetrics.gap) {
                                PetAvatar(pet: pet, size: InfoCardMetrics.iconColumn)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(pet.name).font(.bouba(.callout, .semibold))
                                    Text("\(store.isOwner(of: pet.id) ? "Owner" : "Sitter") · \(pet.subtitle)")
                                        .font(.boubaSecondary(.subhead))
                                        .foregroundStyle(Color.textSecondary)
                                }
                                Spacer()
                                Menu {
                                    PetRemovalMenuItem(pet: pet) { removal = $0 }
                                } label: {
                                    // The same three dots as the pet drawer's menu.
                                    HStack(spacing: 3) {
                                        ForEach(0..<3, id: \.self) { _ in Circle().frame(width: 4, height: 4) }
                                    }
                                    .foregroundStyle(Color.textSecondary)
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                                }
                                .padding(.trailing, -12)
                                .accessibilityLabel("More for \(pet.name)")
                            }
                        }
                        Hairline()
                        Button { showInvites = true } label: {
                            HStack(spacing: InfoCardMetrics.gap) {
                                Image("envelope-open")
                                    .font(.system(size: 17, weight: .semibold))
                                    .frame(width: InfoCardMetrics.iconColumn)
                                    .foregroundStyle(Color.textTertiary)
                                Text("Invites").font(.bouba(.callout, .semibold))
                                Spacer()
                                if !store.invites.isEmpty {
                                    Text("\(store.invites.count)")
                                        .font(.bouba(.footnote, .semibold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 8)
                                        .frame(minWidth: 22, minHeight: 22)
                                        .background(Color.boubaOrange, in: Capsule())
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(CardPressStyle())
                    }

                    if HiddenFeature.homeAccess, store.pets.contains(where: { store.isOwner(of: $0.id) }) {
                        gettingInCard
                    }

                    // Theme on top, then how the Activity page lays out tasks, split by a hairline.
                    InfoCard(title: "Appearance") {
                        AppearancePicker()
                        // Edge to edge: out past the card's 18pt padding, with extra room above and below.
                        Hairline()
                            .padding(.horizontal, -18)
                            .padding(.vertical, 8)
                        ActivityLayoutPicker()
                    }

                    // Delete account lives at the bottom of Edit profile, behind a typed confirmation.
                    VStack(alignment: .leading, spacing: 14) {
                        row("Sign out", icon: "sign-out", color: .dangerText) { confirmSignOut = true }
                    }
                    .card(padding: 18)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(Color.pageBackground)
            .toolbar(.hidden, for: .navigationBar)
            .tabBarInset()
            .refreshable { await store.reload() }
            .petRemovalConfirmation($removal)
            .confirmationDialog("Sign out of Bouba?", isPresented: $confirmSignOut, titleVisibility: .visible) {
                Button("Sign out", role: .destructive) { Task { await store.signOut() } }
            }
            .sheet(isPresented: $showEditProfile) {
                NavigationStack { EditProfileView() }
                    .solidSheet()
            }
            .sheet(isPresented: $showEditHome) {
                EditSharedHomeSheet().solidSheet()
            }
            .sheet(isPresented: $showInvites) {
                NavigationStack {
                    InvitesView(onFinish: { showInvites = false })
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Close", icon: "cross") { showInvites = false }
                            }
                        }
                }
                .solidSheet()
            }
        }
    }

    /// MOCK DATA: the Getting in details every pet starts from (AppStore.mockSharedHome). A pet can
    /// change any field from its own profile.
    private var gettingInCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            InfoCard(title: "Getting in") {
                if store.mockSharedHome.isEmpty {
                    row("Add address, entry and Wi-Fi", icon: "plus") { showEditHome = true }
                } else {
                    HomeAccessRows(home: store.mockSharedHome)
                }
            } accessory: {
                if !store.mockSharedHome.isEmpty {
                    Button("Edit") { showEditHome = true }
                        .font(.bouba(.subhead, .semibold))
                        .foregroundStyle(Color.boubaOrangeText)
                        .accessibilityLabel("Edit shared Getting in details")
                }
            }
            Text("Shared by all your pets. To change something for one pet, edit it from that pet's profile.")
                .font(.boubaSecondary(.footnote))
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, 4)
            NoBackendTag(detail: "Only kept on this phone")
                .padding(.horizontal, 4)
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
                    // Icons sit back in light gray; a colored row (Sign out) keeps its color.
                    .foregroundStyle(color == .primary ? Color.textTertiary : color)
                Text(title).font(.bouba(.callout, .semibold))
                Spacer()
            }
            .foregroundStyle(color)
            .contentShape(Rectangle())
        }
        .buttonStyle(CardPressStyle())
    }
}

// MARK: - Edit profile

/// Change your name, photo and number, or delete your account. Nothing is saved until Save, so Cancel
/// leaves everything as it was. A new number has to be confirmed with a code first; backing out of
/// the code screen saves nothing. The number is MOCK DATA: the backend can't change it yet.
private struct EditProfileView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var phone = ""
    @State private var confirmingPhone = false
    @State private var image: UIImage?
    @State private var photoItem: PhotosPickerItem?
    @State private var loaded = false
    @State private var saving = false
    @State private var error: String?
    @State private var confirmingDelete = false
    /// The second check: "DELETE" has to be typed before the delete button turns on.
    @State private var typingDelete = false
    @State private var typedDelete = ""
    @State private var deleting = false
    @FocusState private var nameFocused: Bool
    @FocusState private var phoneFocused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var savedPhone: PhoneNumber? { store.mockPhone ?? store.me?.phone }
    private var phoneDigits: String { String(phone.filter(\.isNumber).prefix(10)) }
    private var newPhone: PhoneNumber? { phoneDigits.count == 10 ? PhoneNumber(phoneDigits) : nil }
    private var phoneChanged: Bool { newPhone != nil && newPhone != savedPhone }
    /// A blank number field (someone outside the US, whose number can't be shown here) leaves it as is.
    private var canSave: Bool { !trimmed.isEmpty && (phoneDigits.isEmpty || newPhone != nil) }

    var body: some View {
        // The content is at least as tall as the sheet, so Delete account sits at the very bottom.
        // Ignoring the keyboard keeps it there (under the keyboard) instead of riding up beside the field.
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 24) {
                    photoPicker

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Name").font(.bouba(.body, .semibold))
                        TextField("Your name", text: $name)
                            .textContentType(.givenName)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .focused($nameFocused)
                            .submitLabel(.done)
                            .onSubmit(save)
                            .font(.bouba(.title3))
                            .fieldStyle()
                        Text(error ?? "Everyone you care for pets with sees this.")
                            .font(.boubaSecondary(.footnote))
                            .foregroundStyle(error == nil ? Color.textSecondary : Color.dangerText)
                            .padding(.horizontal, 4)
                    }

                    if HiddenFeature.phoneChange {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Phone number").font(.bouba(.body, .semibold))
                        SignInPhoneField(text: $phone, focused: $phoneFocused)
                        Text(phoneChanged ? "We'll text a code to your new number to confirm it." : "Used to sign in.")
                            .font(.boubaSecondary(.footnote))
                            .foregroundStyle(Color.textSecondary)
                            .padding(.horizontal, 4)
                        NoBackendTag(detail: "A new number is only kept on this phone. You still sign in with the old one")
                            .padding(.horizontal, 4)
                    }
                    }

                    Spacer(minLength: 24)

                    HStack(spacing: 8) {
                        Button("Delete account", role: .destructive) { confirmingDelete = true }
                            .font(.bouba(.callout, .semibold))
                            .foregroundStyle(Color.dangerText)
                            .disabled(deleting)
                        if deleting { ProgressView() }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 8)
                .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
        .ignoresSafeArea(.keyboard)
        .background(Color(.systemBackground))
        .navigationTitle("Edit profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", icon: "cross") { dismiss() }
                    .tint(Color.primary)
            }
            ToolbarItem(placement: .confirmationAction) {
                if saving {
                    ProgressView()
                } else {
                    Button("Save", action: save)
                        .font(.bouba(.callout, .semibold))
                        .disabled(!canSave)
                }
            }
        }
        .navigationDestination(isPresented: $confirmingPhone) {
            if let newPhone {
                VerifyCodeView(phone: newPhone, path: .constant([])) {
                    store.mockPhone = newPhone
                    commit()
                }
            }
        }
        .confirmationDialog("Delete your account?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete account", role: .destructive) {
                typedDelete = ""
                typingDelete = true
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Pets only you own are deleted with their routines and history. You leave every other pet's team. This can\u{2019}t be undone.")
        }
        .alert("Type \u{201C}DELETE\u{201D} to confirm", isPresented: $typingDelete) {
            TextField("DELETE", text: $typedDelete)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
            Button("Delete account", role: .destructive) {
                guard deleteTyped else { return }
                deleting = true
                Task {
                    await store.deleteAccount()
                    deleting = false
                    dismiss()
                }
            }
            .disabled(!deleteTyped)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your account will be deleted right away.")
        }
        .onAppear {
            guard !loaded else { return }
            loaded = true
            name = store.myName
            // US numbers only: the field is a 10-digit +1 number.
            if let e164 = savedPhone?.e164, e164.hasPrefix("+1"), e164.count == 12 { phone = String(e164.dropFirst(2)) }
        }
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let picked = UIImage(data: data) {
                    image = picked
                }
            }
        }
    }

    private var photoPicker: some View {
        let color = store.me?.color ?? .boubaOrange
        let photoPath = store.me?.photoPath
        let savedName = store.myName
        return PhotosPicker(selection: $photoItem, matching: .images) {
            ZStack(alignment: .bottomTrailing) {
                InitialsAvatar(name: trimmed.isEmpty ? savedName : trimmed, color: color, size: 120,
                               photoPath: photoPath, picked: image)
                Image("camera")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color(.systemGray))
                    .frame(width: 32, height: 32)
                    .background(Color(.systemGray5), in: Circle())
                    .padding(3)
                    .background(Color(.systemBackground), in: Circle())
            }
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Change photo")
        .frame(maxWidth: .infinity)
    }

    private var deleteTyped: Bool {
        typedDelete.trimmingCharacters(in: .whitespaces).caseInsensitiveCompare("DELETE") == .orderedSame
    }

    /// A new number goes to the code screen first; everything else saves straight away.
    private func save() {
        guard canSave, !saving else { return }
        if phoneChanged {
            nameFocused = false
            phoneFocused = false
            confirmingPhone = true
        } else {
            commit()
        }
    }

    private func commit() {
        guard !saving else { return }
        saving = true
        error = nil
        Task {
            do {
                try await store.updateProfile(name: trimmed, photo: image)
                dismiss()
            } catch {
                self.error = error.localizedDescription
            }
            saving = false
        }
    }
}

// MARK: - Appearance

/// Three white tiles (Light, Dark, System), each with its icon and label inside. The chosen one's
/// light gray border turns into an orange ring, and its label turns orange.
private struct AppearancePicker: View {
    @Environment(AppStore.self) private var store
    private var appearance: AppAppearance { store.appearance }

    var body: some View {
        HStack(spacing: 12) {
            ForEach(AppAppearance.allCases) { option in
                let selected = option == appearance
                Button {
                    store.appearance = option
                } label: {
                    AppearanceTile(option: option, isSelected: selected)
                }
                .buttonStyle(InstantSelectStyle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(option.title)
                .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
            }
        }
        .boubaFeedback(.boubaSelect, trigger: appearance)
    }
}

private struct AppearanceTile: View {
    let option: AppAppearance
    let isSelected: Bool

    var body: some View {
        SettingTile(title: option.title, isSelected: isSelected) {
            Image(option.icon)
                .font(.system(size: 22, weight: .semibold))
        }
    }
}

/// Grid or List for the Activity page, as two tiles that look and behave like the theme tiles.
private struct ActivityLayoutPicker: View {
    @Environment(AppStore.self) private var store
    private var layout: ActivityLayout { store.activityLayout }

    var body: some View {
        HStack(spacing: 12) {
            ForEach(ActivityLayout.allCases) { option in
                let selected = option == layout
                Button {
                    store.activityLayout = option
                } label: {
                    SettingTile(title: option.title, isSelected: selected) {
                        LayoutGlyph(layout: option)
                    }
                }
                .buttonStyle(InstantSelectStyle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(option.title) layout")
                .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
            }
        }
        .boubaFeedback(.boubaSelect, trigger: layout)
    }
}

/// A white tile with an icon over a label. Selected, the gray border becomes an orange ring and
/// the icon and label turn orange.
private struct SettingTile<Icon: View>: View {
    let title: String
    let isSelected: Bool
    @ViewBuilder var icon: Icon

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        VStack(spacing: 6) {
            icon
                .foregroundStyle(isSelected ? Color.boubaOrange : Color.textTertiary)
            Text(title)
                .font(.bouba(.subhead, .semibold))
                .foregroundStyle(isSelected ? Color.boubaOrangeText : Color.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.systemBackground), in: shape)
        .overlay {
            shape.strokeBorder(isSelected ? Color.boubaOrange : Color(.systemGray5),
                               lineWidth: isSelected ? 2 : 1)
        }
        .instantSelection()
        .contentShape(shape)
    }
}

/// Small drawings of the two layouts, sized to sit where the theme tiles' icons do:
/// four squares for the grid, three rows for the list.
private struct LayoutGlyph: View {
    let layout: ActivityLayout
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 24

    var body: some View {
        let gap = size * 0.14
        let cell = (size - gap) / 2
        Group {
            switch layout {
            case .grid:
                VStack(spacing: gap) {
                    ForEach(0..<2, id: \.self) { _ in
                        HStack(spacing: gap) {
                            ForEach(0..<2, id: \.self) { _ in
                                RoundedRectangle(cornerRadius: cell * 0.3, style: .continuous)
                                    .frame(width: cell, height: cell)
                            }
                        }
                    }
                }
            case .list:
                let row = (size - gap * 2) / 3
                VStack(spacing: gap) {
                    ForEach(0..<3, id: \.self) { _ in
                        HStack(spacing: gap) {
                            RoundedRectangle(cornerRadius: row * 0.3, style: .continuous)
                                .frame(width: row, height: row)
                            Capsule()
                                .frame(height: row * 0.55)
                        }
                    }
                }
            }
        }
        .frame(width: size, height: size)
        // Matches the outline icons' visual height in the theme tiles.
        .frame(height: 28)
        .accessibilityHidden(true)
    }
}

private extension AppAppearance {
    var icon: String {
        switch self {
        case .light: "sun"
        case .dark: "moon"
        case .system: "smartphone"
        }
    }
}
