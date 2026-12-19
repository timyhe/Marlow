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
    /// Set when the avatar has a photo: Remove image takes Change color's place and hands back to the icon.
    var onRemovePhoto: (() -> Void)? = nil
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
    /// Set once the camera or library hands back a photo, so the sheet closes when the picker has gone
    /// (closing it while the picker is still on screen does nothing).
    @State private var pickedPhoto = false

    init(species: Species, color: Int, allowsColorChange: Bool = true,
         onPhoto: @escaping (UIImage) -> Void, onColor: @escaping (Int) -> Void = { _ in },
         onRemovePhoto: (() -> Void)? = nil,
         savePhoto: ((UIImage) async -> Bool)? = nil) {
        self.species = species
        self.color = color
        self.allowsColorChange = allowsColorChange
        self.onPhoto = onPhoto
        self.onColor = onColor
        self.onRemovePhoto = onRemovePhoto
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
        .presentationDetents([.height(showingColor ? Self.colorHeight : (allowsColorChange || onRemovePhoto != nil ? Self.optionsHeight : Self.photoOptionsHeight))])
        .background(SheetHeight(height: showingColor ? Self.colorHeight : (allowsColorChange || onRemovePhoto != nil ? Self.optionsHeight : Self.photoOptionsHeight)))
        .presentationDragIndicator(.hidden)
        .solidSheet()
        .fullScreenCover(isPresented: $showCamera, onDismiss: { if pickedPhoto && savePhoto == nil { dismiss() } }) {
            if let savePhoto {
                SavingCameraPicker { image in
                    await savePhoto(image)
                }
                .ignoresSafeArea()
            } else {
                CameraPicker { image in
                    handlePickedPhoto(image)
                }
                .ignoresSafeArea()
            }
        }
        .sheet(isPresented: $showLibrary) {
            if let savePhoto {
                SavingPhotoPicker { image in
                    await savePhoto(image)
                }
                .ignoresSafeArea()
            } else {
                LibraryPhotoPicker { image in
                    handlePickedPhoto(image)
                    dismiss()
                }
                .ignoresSafeArea()
            }
        }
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
                .tint(Color.marlowOrange)
            }
        } else {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Close", icon: "cross") { dismiss() }
                    .tint(Color.primary)
            }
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
            if let onRemovePhoto {
                Hairline()
                row("Remove image", icon: "trash") {
                    onRemovePhoto()
                    dismiss()
                }
            } else if allowsColorChange {
                Hairline()
                row("Change color", icon: "drop", opens: true) { setShowingColor(true) }
            }
        }
        .rowCard(bottom: 10)
    }

    /// The page and the sheet's height change in one animation, so the swatches grow into view with the sheet.
    private func setShowingColor(_ on: Bool) {
        withAnimation(reduceMotion ? .marlowFade : .snappy) {
            showingColor = on
        }
    }

    /// A picked photo is applied immediately in the normal (non-save) flow.
    private func handlePickedPhoto(_ image: UIImage) {
        pickedPhoto = true
        onPhoto(image)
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
                Text(title).font(.marlow(.body, .semibold))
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

// MARK: - Native photo pickers (profile save flow)

/// Wraps the native photo picker so a selection is confirmed with a check button that shows loading
/// while the photo is saved, then dismisses the whole lightbox flow on success.
private struct SavingPhotoPicker: UIViewControllerRepresentable {
    var onSave: (UIImage) async -> Bool
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UINavigationController {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        config.selectionLimit = 1
        config.selection = .ordered
        config.preferredAssetRepresentationMode = .current

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator

        let nav = UINavigationController(rootViewController: picker)
        picker.navigationItem.title = "Choose Photo"
        picker.navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close, target: context.coordinator, action: #selector(Coordinator.cancel))
        let check = UIBarButtonItem(
            image: UIImage(systemName: "checkmark"), style: .prominent,
            target: context.coordinator, action: #selector(Coordinator.confirm))
        check.tintColor = UIColor(Color.marlowOrange)
        check.isEnabled = false
        picker.navigationItem.rightBarButtonItem = check
        context.coordinator.checkButton = check
        context.coordinator.dismiss = { dismiss() }
        return nav
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        context.coordinator.onSave = onSave
        context.coordinator.dismiss = { dismiss() }
    }

    func makeCoordinator() -> Coordinator { Coordinator(onSave: onSave) }

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        var onSave: (UIImage) async -> Bool
        var dismiss: () -> Void = {}
        weak var checkButton: UIBarButtonItem?
        private var selection: PHPickerResult?
        private var isSaving = false

        init(onSave: @escaping (UIImage) async -> Bool) { self.onSave = onSave }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            selection = results.first
            checkButton?.isEnabled = selection != nil
        }

        @objc func cancel() { guard !isSaving else { return }; dismiss() }

        @objc func confirm() {
            guard !isSaving, let selection else { return }
            isSaving = true
            let spinner = UIActivityIndicatorView(style: .medium)
            spinner.startAnimating()
            checkButton?.customView = spinner
            checkButton?.isEnabled = false
            Task { @MainActor in
                let image = await Self.loadImage(from: selection)
                guard let image else {
                    isSaving = false
                    checkButton?.customView = nil
                    checkButton?.image = UIImage(systemName: "checkmark")
                    checkButton?.isEnabled = self.selection != nil
                    return
                }
                let ok = await onSave(image)
                isSaving = false
                if ok {
                    dismiss()
                } else {
                    checkButton?.customView = nil
                    checkButton?.image = UIImage(systemName: "checkmark")
                    checkButton?.isEnabled = true
                }
            }
        }

        private static func loadImage(from result: PHPickerResult) async -> UIImage? {
            await withCheckedContinuation { cont in
                if result.itemProvider.canLoadObject(ofClass: UIImage.self) {
                    result.itemProvider.loadObject(ofClass: UIImage.self) { obj, _ in
                        cont.resume(returning: obj as? UIImage)
                    }
                } else {
                    result.itemProvider.loadDataRepresentation(forTypeIdentifier: "public.image") { data, _ in
                        cont.resume(returning: data.flatMap(UIImage.init(data:)))
                    }
                }
            }
        }
    }
}

/// Presents the system camera and saves the captured photo with the same check-button loading behavior.
private struct SavingCameraPicker: UIViewControllerRepresentable {
    var onSave: (UIImage) async -> Bool
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        context.coordinator.dismiss = { dismiss() }
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {
        context.coordinator.onSave = onSave
        context.coordinator.dismiss = { dismiss() }
    }

    func makeCoordinator() -> Coordinator { Coordinator(onSave: onSave) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        var onSave: (UIImage) async -> Bool
        var dismiss: () -> Void = {}
        private var isSaving = false
        init(onSave: @escaping (UIImage) async -> Bool) { self.onSave = onSave }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            guard !isSaving, let image = info[.originalImage] as? UIImage else { return }
            isSaving = true
            // Show loading on the picker while saving.
            let overlay = UIActivityIndicatorView(style: .large)
            overlay.translatesAutoresizingMaskIntoConstraints = false
            overlay.color = .white
            let bg = UIView()
            bg.backgroundColor = UIColor.black.withAlphaComponent(0.35)
            bg.translatesAutoresizingMaskIntoConstraints = false
            bg.addSubview(overlay)
            picker.view.addSubview(bg)
            NSLayoutConstraint.activate([
                bg.leadingAnchor.constraint(equalTo: picker.view.leadingAnchor),
                bg.trailingAnchor.constraint(equalTo: picker.view.trailingAnchor),
                bg.topAnchor.constraint(equalTo: picker.view.topAnchor),
                bg.bottomAnchor.constraint(equalTo: picker.view.bottomAnchor),
                overlay.centerXAnchor.constraint(equalTo: bg.centerXAnchor),
                overlay.centerYAnchor.constraint(equalTo: bg.centerYAnchor),
            ])
            overlay.startAnimating()
            picker.view.isUserInteractionEnabled = false
            Task { @MainActor in
                let ok = await onSave(image)
                isSaving = false
                if ok {
                    dismiss()
                } else {
                    bg.removeFromSuperview()
                    picker.view.isUserInteractionEnabled = true
                }
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            guard !isSaving else { return }
            dismiss()
        }
    }
}

/// Simple library picker for the non-save (immediate) flow.
private struct LibraryPhotoPicker: UIViewControllerRepresentable {
    var onPick: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        config.selectionLimit = 1
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick, dismiss: { dismiss() }) }

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let onPick: (UIImage) -> Void
        let dismiss: () -> Void
        init(onPick: @escaping (UIImage) -> Void, dismiss: @escaping () -> Void) {
            self.onPick = onPick; self.dismiss = dismiss
        }
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            guard let result = results.first else { dismiss(); return }
            if result.itemProvider.canLoadObject(ofClass: UIImage.self) {
                result.itemProvider.loadObject(ofClass: UIImage.self) { [onPick, dismiss] obj, _ in
                    DispatchQueue.main.async {
                        if let image = obj as? UIImage { onPick(image) }
                        else { dismiss() }
                    }
                }
            } else {
                result.itemProvider.loadDataRepresentation(forTypeIdentifier: "public.image") { [onPick, dismiss] data, _ in
                    DispatchQueue.main.async {
                        if let data, let image = UIImage(data: data) { onPick(image) }
                        else { dismiss() }
                    }
                }
            }
        }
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
                .animation(.marlowMoveOrFade, value: selected)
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
            .marlowFeedback(.marlowTick, trigger: selected)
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
/// The task detail sheet uses it too: its content grows after an edit made in a sheet stacked on top of it.
struct SheetHeight: UIViewRepresentable {
    /// The sheet's height; nil opens it at full height only.
    let height: CGFloat?
    /// Also offers full height above `height`. A sheet already at full height stays there.
    var expandable = false

    func makeUIView(context: Context) -> UIView { UIView() }

    func updateUIView(_ view: UIView, context: Context) {
        let height = height
        let expandable = expandable
        DispatchQueue.main.async {
            var responder: UIResponder? = view
            while let next = responder?.next {
                if let controller = next as? UIViewController, let sheet = controller.sheetPresentationController {
                    typealias Detent = UISheetPresentationController.Detent
                    var detents: [Detent] = []
                    if let height {
                        detents.append(.custom(identifier: Detent.Identifier("Height:\(height)")) { _ in height })
                    }
                    if height == nil || expandable { detents.append(.large()) }
                    let ids = detents.map(\.identifier)
                    let keepLarge = sheet.selectedDetentIdentifier == .large && ids.contains(.large)
                    let selected = keepLarge ? Detent.Identifier.large : ids[0]
                    guard sheet.detents.map(\.identifier) != ids || sheet.selectedDetentIdentifier != selected else { return }
                    sheet.animateChanges {
                        sheet.detents = detents
                        sheet.selectedDetentIdentifier = selected
                    }
                    return
                }
                responder = next
            }
        }
    }
}
