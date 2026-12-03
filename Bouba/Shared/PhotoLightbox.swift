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
}

extension View {
    /// Presents a black, full-screen lightbox while `item` is set.
    func photoLightbox(_ item: Binding<LightboxItem?>) -> some View {
        fullScreenCover(item: item) { PhotoLightbox(item: $0) }
    }
}

/// Black full-screen viewer: pinch or double-tap to zoom, swipe between photos, close at top right.
struct PhotoLightbox: View {
    @Environment(\.dismiss) private var dismiss
    let item: LightboxItem
    @State private var index: Int

    init(item: LightboxItem) {
        self.item = item
        _index = State(initialValue: item.index)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()

            TabView(selection: $index) {
                ForEach(Array(item.photos.enumerated()), id: \.element.id) { i, photo in
                    page(photo)
                        .ignoresSafeArea()
                        .tag(i)
                        .accessibilityLabel("Photo \(i + 1) of \(item.photos.count)")
                }
            }
            .tabViewStyle(.page(indexDisplayMode: item.photos.count > 1 ? .automatic : .never))
            .ignoresSafeArea()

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
            .accessibilityLabel("Close")
        }
        .presentationBackground(.black)
        .statusBarHidden()
    }

    @ViewBuilder private func page(_ photo: Photo) -> some View {
        if let image = photo.image ?? photo.path.flatMap({ PhotoCache.shared.images[$0] }) {
            ZoomableImage(image: image)
        } else {
            ProgressView()
                .tint(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .task { if let path = photo.path { await PhotoCache.shared.load(path) } }
        }
    }
}

/// A UIScrollView-backed image, for native pinch zoom, panning and bounce.
private struct ZoomableImage: UIViewRepresentable {
    let image: UIImage

    func makeUIView(context: Context) -> ZoomScrollView {
        ZoomScrollView(image: image)
    }

    func updateUIView(_ view: ZoomScrollView, context: Context) {
        if view.imageView.image !== image { view.imageView.image = image; view.setNeedsLayout() }
    }
}

private final class ZoomScrollView: UIScrollView, UIScrollViewDelegate {
    let imageView = UIImageView()
    private var lastBounds: CGSize = .zero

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

    func scrollViewDidZoom(_ scrollView: UIScrollView) { center() }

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
/// last tile to add more. The picker selects continuously, so photos load while it's still up
/// instead of popping in after it closes.
struct EditablePhotoGrid: View {
    @Binding var photos: [Photo]
    var maxCount: Int = 3
    var emptyTitle: String = "Add photos"
    var emptyHeight: CGFloat = 140
    var cellHeight: CGFloat = 110

    @State private var showingPicker = false
    /// The picker's own selection, kept in step with `photos`.
    @State private var items: [PhotosPickerItem] = []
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

    var body: some View {
        Group {
            if photos.isEmpty && loading.isEmpty {
                Button { showingPicker = true } label: { emptyTile }
                    .buttonStyle(PressableStyle())
            } else {
                LazyVGrid(columns: grid, spacing: 8) {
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
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Presented from the grid as a whole, not from a tile: the tiles swap as photos arrive,
        // and a picker attached to a tile that goes away is closed at once, with no animation.
        .photosPicker(isPresented: $showingPicker, selection: $items, maxSelectionCount: pickerLimit,
                      selectionBehavior: .continuousAndOrdered, matching: .images, photoLibrary: .shared())
        .photoLightbox($lightbox)
        .onChange(of: items) { old, new in sync(from: old, to: new) }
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
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 24, height: 24)
                    .background(.white, in: Circle())
                    // Lifts the white circle off light photos.
                    .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
                    .padding(6)
                    // A bigger hit area than the 24pt circle.
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove photo \(index + 1)")
        }
    }

    private var emptyTile: some View {
        VStack(spacing: 10) {
            Image("photos").font(.system(size: 30))
            Text(emptyTitle).font(.bouba(.callout, .semibold))
        }
        .foregroundStyle(Color.textSecondary)
        .frame(maxWidth: .infinity)
        .frame(height: emptyHeight)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color(.systemGray3), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [10, 8]))
        }
    }

    private var addTile: some View {
        Image("plus")
            .font(.system(size: 24, weight: .semibold))
            .foregroundStyle(Color.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: cellHeight)
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color(.systemGray3), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [8, 6]))
            }
            .accessibilityLabel("Add photos")
    }

    private func remove(_ photo: Photo) {
        withAnimation(.snappy) {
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
