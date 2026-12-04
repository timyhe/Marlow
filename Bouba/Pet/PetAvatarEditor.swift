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

/// Take photo, Choose photo or Change color, as rows in one card. Change color opens a page in the sheet
/// with the avatar over the swatches. A new photo or color is handed back and the sheet closes.
struct PetAvatarSheet: View {
    let species: Species
    /// The color the avatar has now, an index into `Pet.palette`.
    let color: Int
    var onPhoto: (UIImage) -> Void
    var onColor: (Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var path: [Page] = []
    @State private var detent = PetAvatarSheet.optionsDetent
    @State private var showCamera = false
    @State private var showLibrary = false
    @State private var libraryItem: PhotosPickerItem?
    /// Set once the camera or library hands back a photo, so the sheet closes when the picker has gone
    /// (closing it while the picker is still on screen does nothing).
    @State private var pickedPhoto = false

    private enum Page: Hashable { case color }

    private static let optionsDetent = PresentationDetent.height(262)
    private static let colorDetent = PresentationDetent.height(336)

    var body: some View {
        NavigationStack(path: $path) {
            options
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .frame(maxHeight: .infinity, alignment: .top)
                .navigationTitle("Edit photo")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Close", icon: "cross") { dismiss() }
                            .tint(Color.primary)
                    }
                }
                .navigationDestination(for: Page.self) { _ in
                    PetColorPage(species: species, initial: color) { picked in
                        onColor(picked)
                        dismiss()
                    }
                }
        }
        .presentationDetents([Self.optionsDetent, Self.colorDetent], selection: $detent)
        .presentationDragIndicator(.hidden)
        .solidSheet()
        .onChange(of: path) { _, path in
            withAnimation(.snappy) { detent = path.isEmpty ? Self.optionsDetent : Self.colorDetent }
        }
        .fullScreenCover(isPresented: $showCamera, onDismiss: { if pickedPhoto { dismiss() } }) {
            CameraPicker { image in
                pickedPhoto = true
                onPhoto(image)
            }
            .ignoresSafeArea()
        }
        .photosPicker(isPresented: $showLibrary, selection: $libraryItem, matching: .images)
        .onChange(of: libraryItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    onPhoto(image)
                    pickedPhoto = true
                    if !showLibrary { dismiss() }
                }
                libraryItem = nil
            }
        }
        .onChange(of: showLibrary) { _, showing in
            if !showing && pickedPhoto { dismiss() }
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
            Hairline()
            // MOCK DATA: a picked color is kept on this phone only (MockPetColors).
            row("Change color", icon: "drop", opens: true) { path.append(.color) }
        }
        .rowCard(bottom: 10)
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
    var onDone: (Int) -> Void
    @State private var selected: Int
    /// The rows under the first fade in once the sheet has grown. The page keeps the shorter sheet's frame
    /// until then, so they were cut off and popped in at the end.
    @State private var lowerRowsShown = false

    init(species: Species, initial: Int, onDone: @escaping (Int) -> Void) {
        self.species = species
        self.onDone = onDone
        _selected = State(initialValue: initial)
    }

    private let columnCount = 5

    var body: some View {
        // In a scroll view, which takes the header's inset from the moment it's pushed. Laid out plain, the page slid
        // in tucked under the header and dropped into place once the push ended.
        ScrollView {
            content
        }
        .scrollBounceBehavior(.basedOnSize)
        .navigationTitle("Change color")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done", icon: "check") { onDone(selected) }
                    .tint(Color.boubaOrange)
            }
        }
    }

    private var content: some View {
        VStack(spacing: 28) {
            PetAvatar(photoPath: nil, species: species, color: Pet.palette[selected], size: 120)
                .animation(.boubaMoveOrFade, value: selected)
                // Shrinks and pops with each new color, like the swatch that was tapped.
                .changePop(on: selected)
                .accessibilityHidden(true)

            // Not lazy, so every swatch is drawn while the sheet grows.
            Grid(horizontalSpacing: 0, verticalSpacing: 14) {
                ForEach(Array(stride(from: 0, to: Pet.paletteOrder.count, by: columnCount)), id: \.self) { start in
                    GridRow {
                        ForEach(Pet.paletteOrder[start..<min(start + columnCount, Pet.paletteOrder.count)], id: \.self) { i in
                            swatch(i).frame(maxWidth: .infinity)
                        }
                    }
                    .opacity(start == 0 || lowerRowsShown ? 1 : 0)
                }
            }
            // One haptic for the grid; on each swatch it fired once per swatch.
            .boubaFeedback(.boubaTick, trigger: selected)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .onAppear {
            // Starts as the sheet finishes growing, about 0.45s after the push, so the row fades up from nothing.
            withAnimation(.easeOut(duration: 0.3).delay(0.45)) { lowerRowsShown = true }
        }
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
