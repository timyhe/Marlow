import PhotosUI
import SwiftUI

// MARK: - Avatar with its edit badge

/// A pet's avatar with a pencil badge on its corner. Tapping it opens `PetAvatarSheet`.
/// Used when adding a pet and on Edit profile, so the photo changes the same way in both.
struct EditablePetAvatar: View {
    let species: Species
    let color: Color
    var photoPath: String? = nil
    var photo: UIImage?
    var size: CGFloat = 132
    /// The ring around the pencil badge: the color of whatever the avatar sits on, so the badge looks cut out of it.
    var background: Color = .surface
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottomTrailing) {
                PetAvatar(photoPath: photoPath, species: species, color: color, size: size, picked: photo)

                Image("pencil")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color(.systemGray))
                    .frame(width: 32, height: 32)
                    .background(Color(.systemGray5), in: Circle())
                    // Solid ring drawn as a disc behind, so no fringe shows around it.
                    .padding(3)
                    .background(background, in: Circle())
            }
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Edit photo")
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Sheet

/// Choose a photo (and optionally take one or change color) from a compact action card.
/// A new photo or color is handed back and the sheet closes.
struct PetAvatarSheet: View {
    let species: Species
    /// The color the avatar has now, an index into `Pet.palette`.
    let color: Int
    var allowsColorChange = true
    var onPhoto: (UIImage) -> Void
    var onColor: (Int) -> Void
    /// When set, picking a photo stages it and the check button saves it (with a loading state)
    /// instead of applying it immediately. Used for profile photo updates.
    var savePhoto: ((UIImage) async -> Bool)? = nil

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Change color swaps in on the same screen rather than being pushed: a pushed page keeps the shorter
    /// sheet's frame until the sheet has grown, which cut off the lower swatches on the way in.
    @State private var showingColor = false
    @State private var pickedColor: Int
    @State private var showCamera = false
    @State private var showLibrary = false
    @State private var libraryItem: PhotosPickerItem?
    /// Set once the camera or library hands back a photo, so the sheet closes when the picker has gone
    /// (closing it while the picker is still on screen does nothing).
    @State private var pickedPhoto = false
    /// A photo waiting to be confirmed when `savePhoto` is set.
    @State private var stagedPhoto: UIImage?
    @State private var isSaving = false

    init(species: Species, color: Int, allowsColorChange: Bool = true,
         onPhoto: @escaping (UIImage) -> Void, onColor: @escaping (Int) -> Void = { _ in },
         savePhoto: ((UIImage) async -> Bool)? = nil) {
        self.species = species
        self.color = color
        self.allowsColorChange = allowsColorChange
        self.onPhoto = onPhoto
        self.onColor = onColor
        self.savePhoto = savePhoto
        _pickedColor = State(initialValue: color)
    }

    private static let optionsHeight: CGFloat = 262
    private static let photoOptionsHeight: CGFloat = 210
    private static let colorHeight: CGFloat = 336

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                if showingColor {
                    PetColorPage(species: species, selected: $pickedColor)
                        .transition(pageTransition(forward: true))
                } else {
                    options
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .transition(pageTransition(forward: false))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .navigationTitle(showingColor ? "Change color" : "Edit photo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
        }
        .presentationDetents([.height(showingColor ? Self.colorHeight : (allowsColorChange ? Self.optionsHeight : Self.photoOptionsHeight))])
        .background(SheetHeight(height: showingColor ? Self.colorHeight : (allowsColorChange ? Self.optionsHeight : Self.photoOptionsHeight)))
        .presentationDragIndicator(.hidden)
        .solidSheet()
        .fullScreenCover(isPresented: $showCamera, onDismiss: { if pickedPhoto && savePhoto == nil { dismiss() } }) {
            CameraPicker { image in
                handlePickedPhoto(image)
            }
            .ignoresSafeArea()
        }
        .photosPicker(isPresented: $showLibrary, selection: $libraryItem, matching: .images)
        .onChange(of: libraryItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    handlePickedPhoto(image)
                    if savePhoto == nil && !showLibrary { dismiss() }
                }
                libraryItem = nil
            }
        }
        .onChange(of: showLibrary) { _, showing in
            if !showing && pickedPhoto && savePhoto == nil { dismiss() }
        }
        .interactiveDismissDisabled(isSaving)
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if showingColor {
            ToolbarItem(placement: .topBarLeading) {
                Button("Back", icon: "chevron-left") { setShowingColor(false) }
                    .tint(Color.primary)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Done", icon: "check") {
                    onColor(pickedColor)
                    dismiss()
                }
                .tint(Color.boubaOrange)
            }
        } else if savePhoto != nil {
            ToolbarItem(placement: .topBarLeading) {
                Button("Close", icon: "cross") { dismiss() }
                    .tint(Color.primary)
                    .disabled(isSaving)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(action: confirmPhoto) {
                    if isSaving {
                        ProgressView().controlSize(.small)
                    } else {
                        Label("Save", image: "check")
                    }
                }
                .tint(Color.boubaOrange)
                .disabled(stagedPhoto == nil || isSaving)
            }
        } else {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Close", icon: "cross") { dismiss() }
                    .tint(Color.primary)
            }
        }
    }

    private func confirmPhoto() {
        guard let stagedPhoto, let savePhoto else { return }
        isSaving = true
        Task {
            let ok = await savePhoto(stagedPhoto)
            isSaving = false
            // The save handler may dismiss the hosting lightbox; fall back to dismissing the sheet.
            if ok { dismiss() }
        }
    }

    private var options: some View {
        VStack(alignment: .leading, spacing: 8) {
            row("Take photo", icon: "camera") { showCamera = true }
                // No camera in the simulator.
                .disabled(!CameraPicker.isAvailable)
                .opacity(CameraPicker.isAvailable ? 1 : 0.4)
            Hairline()
            row("Choose photo", icon: "photos") { showLibrary = true }
            if allowsColorChange {
                Hairline()
                row("Change color", icon: "drop", opens: true) { setShowingColor(true) }
            }
        }
        .rowCard(bottom: 10)
    }

    /// The page and the sheet's height change in one animation, so the swatches grow into view with the sheet.
    private func setShowingColor(_ on: Bool) {
        withAnimation(reduceMotion ? .boubaFade : .snappy) {
            showingColor = on
        }
    }

    /// A picked photo is staged for confirmation when `savePhoto` is set; otherwise it's applied at once.
    private func handlePickedPhoto(_ image: UIImage) {
        if savePhoto != nil {
            stagedPhoto = image
        } else {
            pickedPhoto = true
            onPhoto(image)
        }
    }

    /// Slides in from the side it's going to, like a push, with a fade so the outgoing page doesn't linger.
    private func pageTransition(forward: Bool) -> AnyTransition {
        if reduceMotion { return .opacity }
        return .asymmetric(insertion: .move(edge: forward ? .trailing : .leading),
                           removal: .move(edge: forward ? .trailing : .leading))
            .combined(with: .opacity)
    }

    private func row(_ title: String, icon: String, opens: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: InfoCardMetrics.gap) {
                Image(icon)
                    .font(.system(size: 21, weight: .semibold))
                    .frame(width: InfoCardMetrics.iconColumn)
                    .foregroundStyle(Color.textTertiary)
                Text(title).font(.bouba(.body, .semibold))
                Spacer(minLength: 8)
                if opens {
                    Image("chevron-right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 8)
            .foregroundStyle(Color.primary)
            .contentShape(Rectangle())
        }
        .buttonStyle(CardPressStyle())
    }
}

// MARK: - Color page

/// The avatar with the pet's icon on the color being tried, over the palette's swatches.
private struct PetColorPage: View {
    let species: Species
    @Binding var selected: Int

    private let columnCount = 5

    var body: some View {
        VStack(spacing: 28) {
            PetAvatar(photoPath: nil, species: species, color: Pet.palette[selected], size: 120)
                .animation(.boubaMoveOrFade, value: selected)
                // Shrinks and pops with each new color, like the swatch that was tapped.
                .changePop(on: selected)
                .accessibilityHidden(true)

            Grid(horizontalSpacing: 0, verticalSpacing: 14) {
                ForEach(Array(stride(from: 0, to: Pet.paletteOrder.count, by: columnCount)), id: \.self) { start in
                    GridRow {
                        ForEach(Pet.paletteOrder[start..<min(start + columnCount, Pet.paletteOrder.count)], id: \.self) { i in
                            swatch(i).frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            // One haptic for the grid; on each swatch it fired once per swatch.
            .boubaFeedback(.boubaTick, trigger: selected)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    private func swatch(_ i: Int) -> some View {
        let isSelected = selected == i
        return Button {
            selected = i
        } label: {
            Circle()
                .fill(Pet.palette[i])
                .frame(width: 36, height: 36)
                // Room between the swatch and its selected ring; 52pt across either way.
                .padding(8)
                .overlay(Circle().strokeBorder(isSelected ? Pet.palette[i] : .clear, lineWidth: 4.5))
                // Pops as it becomes the pick, after shrinking under the finger.
                .selectionPop(isSelected)
        }
        .buttonStyle(InstantSelectStyle(scale: 0.88))
        .accessibilityLabel(Pet.paletteNames[i])
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Stacked on another sheet (Edit pet), SwiftUI kept the sheet controller's first detent when ours changed, so the
/// sheet never grew for Change color. This hands the height to the controller itself, as onboarding gets for free.
struct SheetHeight: UIViewRepresentable {
    let height: CGFloat

    func makeUIView(context: Context) -> UIView { UIView() }

    func updateUIView(_ view: UIView, context: Context) {
        let height = height
        DispatchQueue.main.async {
            var responder: UIResponder? = view
            while let next = responder?.next {
                if let controller = next as? UIViewController, let sheet = controller.sheetPresentationController {
                    let id = UISheetPresentationController.Detent.Identifier("Height:\(height)")
                    guard sheet.selectedDetentIdentifier != id else { return }
                    sheet.animateChanges {
                        sheet.detents = [.custom(identifier: id) { _ in height }]
                        sheet.selectedDetentIdentifier = id
                    }
                    return
                }
                responder = next
            }
        }
    }
}
