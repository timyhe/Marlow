import SwiftUI
import PhotosUI
import UIKit

// MARK: - Photo

/// A photo that's saved (`path`) or just picked on this phone (`image`).
struct Photo: Identifiable {
    let id: String
    let path: String?
    let image: UIImage?

    init(path: String) {
        id = path
        self.path = path
        image = nil
    }

    init(image: UIImage) {
        id = UUID().uuidString
        path = nil
        self.image = image
    }
}

/// A photo filling its frame, cropped to fit.
struct PhotoView: View {
    let photo: Photo

    var body: some View {
        StoredPhoto(path: photo.path, picked: photo.image) {
            Color.fieldFill.overlay { ProgressView() }
        }
    }
}

// MARK: - Lightbox

/// Photos opened full screen, starting at `index`.
struct LightboxItem: Identifiable {
    let id = UUID()
    let photos: [Photo]
    var index: Int
    /// Optional editor presented from the lightbox, for photos that can be changed here.
    var editSheet: (() -> AnyView)? = nil
}

extension View {
    /// Presents a black, full-screen lightbox while `item` is set.
    func photoLightbox(_ item: Binding<LightboxItem?>) -> some View {
        fullScreenCover(item: item) { PhotoLightbox(item: $0, presented: item) }
    }

    /// Presents the lightbox with a system zoom transition from a matched source view.
    func photoLightbox<ID: Hashable>(_ item: Binding<LightboxItem?>,
                                     zoomSourceID: ID,
                                     in namespace: Namespace.ID) -> some View {
        fullScreenCover(item: item) {
            PhotoLightbox(item: $0, presented: item)
                .navigationTransition(.zoom(sourceID: zoomSourceID, in: namespace))
        }
    }
}

/// Black full-screen viewer: pinch or double-tap to zoom, swipe between photos, drag up or down to
/// dismiss, close at top right.
struct PhotoLightbox: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let item: LightboxItem
    /// Cleared without the cover's own slide-down once a drag has flung the photo away.
    @Binding var presented: LightboxItem?
    @State private var index: Int
    /// How far the photo has been dragged up or down to dismiss it.
    @State private var dragOffset: CGFloat = 0
    @State private var showingEdit = false

    init(item: LightboxItem, presented: Binding<LightboxItem?>) {
        self.item = item
        _presented = presented
        _index = State(initialValue: item.index)
    }

    /// The black fades as the photo is dragged away, showing the screen underneath.
    private var dragProgress: CGFloat { min(abs(dragOffset) / 300, 1) }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.opacity(1 - dragProgress * 0.85).ignoresSafeArea()

            TabView(selection: $index) {
                ForEach(Array(item.photos.enumerated()), id: \.element.id) { i, photo in
                    page(photo)
                        .ignoresSafeArea()
                        .tag(i)
                        .accessibilityLabel("Photo \(i + 1) of \(item.photos.count)")
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            if item.photos.count > 1 {
                VStack {
                    Spacer()
                    LightboxPageIndicator(selection: $index, count: item.photos.count,
                                          reduceMotion: reduceMotion)
                        .padding(.bottom, item.editSheet == nil ? 36 : 100)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .opacity(1 - dragProgress * 2)
            }

            Button { dismiss() } label: {
                Image("cross")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: Circle())
            .padding(.trailing, 16)
            .padding(.top, 8)
            .opacity(1 - dragProgress * 2)
            .accessibilityLabel("Close")
            .accessibilityAction(.escape) { dismiss() }

            if item.editSheet != nil {
                VStack {
                    Spacer()
                    Button { showingEdit = true } label: {
                        Text("Edit photo")
                            .font(.marlow(.body, .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 52)
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.glassLabel)
                    .glassEffect(.regular.interactive(), in: .capsule)
                    .padding(.horizontal, 8)
                        .padding(.bottom, 32)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .opacity(1 - dragProgress * 2)
            }
        }
        // Clear, so the screen underneath shows through as the black fades during a drag.
        .presentationBackground(.clear)
        .statusBarHidden()
        .sheet(isPresented: $showingEdit) {
            if let editSheet = item.editSheet { editSheet() }
        }
    }

    /// Far or fast enough flings the photo off in the drag's direction and closes; otherwise it springs back.
    private func dragEnded(offset: CGFloat, velocity: CGFloat) {
        let projected = offset + velocity * 0.2
        guard abs(projected) > 160 else {
            withAnimation(.marlowMove) { dragOffset = 0 }
            return
        }
        let height = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.screen.bounds.height }.first ?? 1000
        let off: CGFloat = projected > 0 ? height : -height
        withAnimation(reduceMotion ? .marlowFade : .marlowMove) {
            dragOffset = off
        } completion: {
            // The photo is already gone, so skip the cover's own slide-down.
            var t = Transaction()
            t.disablesAnimations = true
            withTransaction(t) { presented = nil }
        }
    }

    /// A stored photo shows once it's downloaded; one picked on this phone shows at once.
    @ViewBuilder private func page(_ photo: Photo) -> some View {
        if let image = photo.image ?? photo.path.flatMap({ PhotoCache.shared.images[$0] }) {
            DraggedImage(image: image, offset: dragOffset, onDrag: { dragOffset = $0 }, onDragEnd: dragEnded)
        } else {
            ProgressView()
                .tint(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .task { if let path = photo.path { await PhotoCache.shared.load(path) } }
        }
    }
}

/// Tappable image positions, with the current page shown as a pill.
private struct LightboxPageIndicator: View {
    @Binding var selection: Int
    let count: Int
    let reduceMotion: Bool

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { page in
                let isSelected = selection == page
                Button {
                    withAnimation(reduceMotion ? nil : .marlowMove) { selection = page }
                } label: {
                    ZStack {
                        if isSelected {
                            Capsule()
                                .fill(Color.lightboxPageIndicatorSelected)
                                .frame(width: 18, height: 6)
                        } else {
                            Circle()
                                .fill(Color.lightboxPageIndicatorUnselected)
                                .frame(width: 6, height: 6)
                        }
                    }
                        .frame(width: isSelected ? 18 : 6, height: 8)
                        .contentShape(Rectangle())
                }
                .buttonStyle(InstantSelectStyle())
                .accessibilityLabel("Photo \(page + 1) of \(count)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .background(Color.lightboxPageIndicatorBackground, in: Capsule())
        .animation(reduceMotion ? nil : .marlowMove, value: selection)
    }
}

/// Feeds the drag offset to the image on every frame, so springs on it animate.
private struct DraggedImage: View, Animatable {
    let image: UIImage
    var offset: CGFloat
    let onDrag: (CGFloat) -> Void
    let onDragEnd: (CGFloat, CGFloat) -> Void

    var animatableData: CGFloat {
        get { offset }
        set { offset = newValue }
    }

    var body: some View {
        ZoomableImage(image: image, dragOffset: offset, onDrag: onDrag, onDragEnd: onDragEnd)
    }
}

/// A UIScrollView-backed image, for native pinch zoom, panning and bounce.
private struct ZoomableImage: UIViewRepresentable {
    let image: UIImage
    /// How far the image is drawn from its resting place.
    var dragOffset: CGFloat = 0
    /// The vertical drag so far, while dragging an unzoomed photo up or down.
    var onDrag: (CGFloat) -> Void = { _ in }
    /// The drag's final offset and velocity, in points and points per second.
    var onDragEnd: (CGFloat, CGFloat) -> Void = { _, _ in }

    func makeUIView(context: Context) -> ZoomScrollView {
        let view = ZoomScrollView(image: image)
        view.onDrag = onDrag
        view.onDragEnd = onDragEnd
        return view
    }

    func updateUIView(_ view: ZoomScrollView, context: Context) {
        view.onDrag = onDrag
        view.onDragEnd = onDragEnd
        if view.imageView.image !== image { view.imageView.image = image; view.setNeedsLayout() }
        view.showDrag(dragOffset)
    }
}

private final class ZoomScrollView: UIScrollView, UIScrollViewDelegate, UIGestureRecognizerDelegate {
    let imageView = UIImageView()
    var onDrag: (CGFloat) -> Void = { _ in }
    var onDragEnd: (CGFloat, CGFloat) -> Void = { _, _ in }
    private var lastBounds: CGSize = .zero
    private lazy var dismissPan = UIPanGestureRecognizer(target: self, action: #selector(handleDismissPan(_:)))

    init(image: UIImage) {
        super.init(frame: .zero)
        delegate = self
        minimumZoomScale = 1
        maximumZoomScale = 5
        bouncesZoom = true
        showsVerticalScrollIndicator = false
        showsHorizontalScrollIndicator = false
        contentInsetAdjustmentBehavior = .never
        decelerationRate = .fast
        backgroundColor = .clear

        imageView.image = image
        imageView.contentMode = .scaleAspectFit
        addSubview(imageView)

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        addGestureRecognizer(doubleTap)

        dismissPan.delegate = self
        addGestureRecognizer(dismissPan)
        // At the fitted size, the lightbox owns vertical drags for dismissal. Letting the
        // scroll view pan too moves its content underneath the lightbox's drag offset.
        panGestureRecognizer.isEnabled = false
    }

    /// Moves and slightly shrinks the image while the scroll view itself stays put. Moving the whole
    /// view changes its safe area mid-drag, which re-fits the image and makes it flicker.
    func showDrag(_ offset: CGFloat) {
        let scale = 1 - min(abs(offset) / 300, 1) * 0.12
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer.sublayerTransform = CATransform3DScale(CATransform3DMakeTranslation(0, offset, 0), scale, scale, 1)
        CATransaction.commit()
    }

    /// Drag to dismiss only starts on an unzoomed photo, and only when the drag is mostly vertical,
    /// so paging sideways and panning a zoomed photo keep working.
    override func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
        guard gesture === dismissPan else { return super.gestureRecognizerShouldBegin(gesture) }
        guard zoomScale <= minimumZoomScale + 0.01 else { return false }
        let v = dismissPan.velocity(in: self)
        return abs(v.y) > abs(v.x) * 1.2
    }

    @objc private func handleDismissPan(_ pan: UIPanGestureRecognizer) {
        let y = pan.translation(in: self).y
        switch pan.state {
        case .changed: onDrag(y)
        case .ended: onDragEnd(y, pan.velocity(in: self).y)
        case .cancelled, .failed: onDragEnd(0, 0)
        default: break
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Fit the image to the screen at zoom 1; re-fit only when the size changes (rotation).
        guard bounds.size != lastBounds, bounds.width > 0, let image = imageView.image,
              image.size.width > 0, image.size.height > 0 else { return }
        lastBounds = bounds.size
        zoomScale = 1
        let scale = min(bounds.width / image.size.width, bounds.height / image.size.height)
        let fitted = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        imageView.frame = CGRect(origin: .zero, size: fitted)
        contentSize = fitted
        center()
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? { imageView }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        center()
        let canPanImage = zoomScale > minimumZoomScale + 0.01
        if panGestureRecognizer.isEnabled != canPanImage {
            panGestureRecognizer.isEnabled = canPanImage
        }
    }

    /// Keeps the image centered while it's smaller than the screen.
    private func center() {
        let dx = max(0, (bounds.width - contentSize.width) / 2)
        let dy = max(0, (bounds.height - contentSize.height) / 2)
        contentInset = UIEdgeInsets(top: dy, left: dx, bottom: dy, right: dx)
    }

    @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        if zoomScale > minimumZoomScale {
            setZoomScale(minimumZoomScale, animated: true)
        } else {
            let point = gesture.location(in: imageView)
            let scale: CGFloat = 2.5
            let size = CGSize(width: bounds.width / scale, height: bounds.height / scale)
            zoom(to: CGRect(x: point.x - size.width / 2, y: point.y - size.height / 2,
                            width: size.width, height: size.height), animated: true)
        }
    }
}

// MARK: - Editable photo grid

/// Picked photos in a grid: tap one to open it in the lightbox, tap its × to remove it, and a
/// last tile to add more. Photos load as spinner tiles once the picker's Add button closes it.
struct EditablePhotoGrid: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var photos: [Photo]
    var maxCount: Int = 3
    var emptyTitle: String = "Add photos"
    var emptyHeight: CGFloat = 140
    var cellHeight: CGFloat = 110

    @State private var showingPicker = false
    /// The picker's own selection, kept in step with `photos`.
    @State private var items: [PhotosPickerItem] = []
    /// Apply picker results after its native confirmation sheet has finished dismissing. Updating
    /// the empty tile to the photo grid during that transition makes Photos' first dismissal jump.
    @State private var appliedItems: [PhotosPickerItem] = []
    /// Which photo each picker item became.
    @State private var photoForItem: [PhotosPickerItem: String] = [:]
    /// Items still loading, shown as spinner tiles.
    @State private var loading: [PhotosPickerItem] = []
    @State private var lightbox: LightboxItem?

    private let grid = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]

    /// Photos added before this picker session (already saved) count toward the max too.
    private var pickerLimit: Int {
        let fromPicker = photos.filter { photoForItem.values.contains($0.id) }.count
        return max(1, maxCount - (photos.count - fromPicker))
    }

    private var isEmpty: Bool { photos.isEmpty && loading.isEmpty }

    var body: some View {
        LazyVGrid(columns: isEmpty ? [GridItem(.flexible())] : grid, spacing: 8) {
            if isEmpty {
                Button { showingPicker = true } label: { emptyTile }
                    .buttonStyle(PressableStyle())
            } else {
                ForEach(Array(photos.enumerated()), id: \.element.id) { i, photo in
                    photoCell(photo, index: i)
                }
                ForEach(loading, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.fieldFill)
                        .frame(height: cellHeight)
                        .overlay { ProgressView() }
                }
                if photos.count + loading.count < maxCount {
                    Button { showingPicker = true } label: { addTile }
                        .buttonStyle(PressableStyle())
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Presented from the grid as a whole, not from a tile: the tiles swap as photos arrive,
        // and a picker attached to a tile that goes away is closed at once, with no animation.
        .photosPicker(isPresented: $showingPicker, selection: $items, maxSelectionCount: pickerLimit,
                      selectionBehavior: .ordered, matching: .images, photoLibrary: .shared())
        // The Photos picker uses the view's tint for its numbered selection marks.
        .tint(colorScheme == .dark ? Color.black : Color.marlowOrange)
        .photoLightbox($lightbox)
        .onChange(of: showingPicker) { _, showing in
            guard !showing else { return }
            let old = appliedItems
            let new = items
            appliedItems = new
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                sync(from: old, to: new)
            }
        }
    }

    private func photoCell(_ photo: Photo, index: Int) -> some View {
        Button {
            lightbox = LightboxItem(photos: photos, index: index)
        } label: {
            // Fill a fixed cell rather than sizing the image, so a wide photo can't widen its column.
            PhotoView(photo: photo)
                .frame(height: cellHeight)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Photo \(index + 1)")
        .accessibilityHint("Opens full screen")
        .overlay(alignment: .topTrailing) {
            Button { remove(photo) } label: {
                Image("cross")
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundStyle(Color.white)
                    .frame(width: 28, height: 28)
                    .background(Color.black, in: Circle())
                    // design-check: allow (user requested white X on black remove control)
                    .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
                    .padding(6)
                    // A bigger hit area than the 24pt circle.
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove photo \(index + 1)")
        }
    }

    /// One light gray for the add tiles' icon, text and dashed outline, so they read as a single mark.
    private static let tileInk = Color.addTileInk

    private var emptyTile: some View {
        VStack(spacing: 10) {
            Image("photos").font(.system(size: 30))
            Text(emptyTitle).font(.marlow(.callout, .semibold))
        }
        .foregroundStyle(Self.tileInk)
        .frame(maxWidth: .infinity)
        .frame(height: emptyHeight)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Self.tileInk, style: .addTile)
        }
    }

    private var addTile: some View {
        Image("plus")
            .font(.system(size: 24, weight: .semibold))
            .foregroundStyle(Self.tileInk)
            .frame(maxWidth: .infinity)
            .frame(height: cellHeight)
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Self.tileInk, style: .addTile)
            }
            .accessibilityLabel("Add photos")
    }

    private func remove(_ photo: Photo) {
        withAnimation(.marlowMoveOrFade) {
            photos.removeAll { $0.id == photo.id }
            if let item = photoForItem.first(where: { $0.value == photo.id })?.key {
                photoForItem[item] = nil
                items.removeAll { $0 == item }
            }
        }
    }

    /// Mirrors picker changes into `photos`: loads newly picked items, drops deselected ones.
    private func sync(from old: [PhotosPickerItem], to new: [PhotosPickerItem]) {
        for item in old where !new.contains(item) {
            loading.removeAll { $0 == item }
            if let id = photoForItem.removeValue(forKey: item) {
                photos.removeAll { $0.id == id }
            }
        }
        let added = new.filter { !old.contains($0) && photoForItem[$0] == nil && !loading.contains($0) }
        guard !added.isEmpty else { return }
        loading.append(contentsOf: added)
        for item in added {
            Task {
                let image = (try? await item.loadTransferable(type: Data.self)).flatMap(UIImage.init(data:))
                // Deselected while loading.
                guard let i = loading.firstIndex(of: item) else { return }
                loading.remove(at: i)
                guard let image else { items.removeAll { $0 == item }; return }
                let photo = Photo(image: image)
                photoForItem[item] = photo.id
                photos.append(photo)
            }
        }
    }
}
