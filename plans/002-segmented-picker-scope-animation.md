# 002 — Animate only the segmented picker's thumb, not what it controls

- **Status**: TODO
- **Commit**: 746f2b6 (plus uncommitted working-tree changes at the time of writing; code excerpts below are the source of truth)
- **Severity**: MEDIUM
- **Category**: Interruptibility / animation scope
- **Estimated scope**: 1 file, ~6 lines

## Problem

`SegmentedPicker` writes the new selection inside `withAnimation`. That makes the **whole state change** animated, not just the thumb. So every screen bound to the picker also animates with this bouncy spring:

- **History** (`Bouba/History/HistoryView.swift:89`): changing the filter makes the timeline rows fade and slide into their new places.
- **Me** (`Bouba/Me/MeView.swift:33`): switching between Owner and Caretaker re-animates everything that depends on `store.role` across the app.
- **Pet profile edit** (`Bouba/Pet/PetProfileView.swift:261`): changing size.

Changing a filter or role should swap content instantly. Only the thumb should slide, to show where the selection went. The `bounce: 0.15` also makes this the one selection indicator that overshoots. The week strip's sliding tile, which plays the same role, uses `bounce: 0`.

```swift
// Bouba/Shared/Components.swift:867-910 — current
struct SegmentedPicker<Value: Hashable>: View {
    @Binding var selection: Value
    let options: [(label: String, value: Value)]
    @Namespace private var thumb
    @Environment(\.colorScheme) private var colorScheme

    init(selection: Binding<Value>, options: [(label: String, value: Value)]) {
        _selection = selection
        self.options = options
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isSelected = option.value == selection
                Button {
                    guard !isSelected else { return }
                    UISelectionFeedbackGenerator().selectionChanged()
                    withAnimation(.spring(duration: 0.3, bounce: 0.15)) { selection = option.value }
                } label: {
                    Text(option.label)
                        // … unchanged …
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(colorScheme == .dark ? Color(white: 0.36) : .white)
                                    .shadow(color: .black.opacity(0.08), radius: 3, y: 1)
                                    .matchedGeometryEffect(id: "thumb", in: thumb)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(2)
        .background(Capsule().fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color(white: 0.96)))
    }
}
```

## Target

- The selection is set with no transaction, so bound content changes instantly.
- An `.animation(_:value:)` attached to the picker's own `HStack` animates only the picker's subtree. The thumb (`matchedGeometryEffect`) slides with `.spring(duration: 0.3, bounce: 0)`.
- With Reduce Motion on, the thumb jumps (`nil` animation), matching the week strip's tile.

```swift
// target (inside body)
Button {
    guard !isSelected else { return }
    UISelectionFeedbackGenerator().selectionChanged()
    selection = option.value
} label: { /* unchanged */ }

// … after the HStack's existing modifiers:
.padding(2)
.background(Capsule().fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color(white: 0.96)))
// Only the thumb slides; what the picker controls changes instantly.
.animation(reduceMotion ? nil : .spring(duration: 0.3, bounce: 0), value: selection)
```

## Repo conventions to follow

- Exemplar for a sliding selection indicator scoped with `.animation(_:value:)`: `Bouba/Activity/ActivityView.swift:715`:
  ```swift
  selectionTile
      .animation(reduceMotion ? nil : .spring(duration: 0.25, bounce: 0), value: store.selectedDate)
  ```
- Reduce Motion is read with `@Environment(\.accessibilityReduceMotion) private var reduceMotion`.

## Steps

1. In `Bouba/Shared/Components.swift`, in `struct SegmentedPicker`, add this below `@Environment(\.colorScheme) private var colorScheme`:
   ```swift
   @Environment(\.accessibilityReduceMotion) private var reduceMotion
   ```
2. In the button action, replace
   `withAnimation(.spring(duration: 0.3, bounce: 0.15)) { selection = option.value }`
   with
   `selection = option.value`
3. After the last modifier on the outer `HStack` (the `.background(Capsule().fill(...))` line), add:
   ```swift
   // Only the thumb slides; what the picker controls changes instantly.
   .animation(reduceMotion ? nil : .spring(duration: 0.3, bounce: 0), value: selection)
   ```

## Boundaries

- Do NOT touch `HistoryView.swift`, `MeView.swift` or `PetProfileView.swift`. They should start snapping as a result of this change. That is the point.
- Do NOT change the thumb's fill, shadow, size or the haptic.
- Do NOT add animation anywhere else.
- If the code doesn't match the excerpt above, STOP and report.

## Verification

- **Mechanical**: `xcodebuild -project Bouba.xcodeproj -scheme Bouba -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/bouba-dd build -quiet; echo "exit=$?"` → `exit=0`.
- **Feel check** (simulator, sample pet loaded):
  - History tab: tap each filter. The white thumb slides to the new segment and stops without overshooting. The timeline below changes **instantly**, with no rows fading or sliding.
  - Me tab: switch Owner ↔ Caretaker. The thumb slides; the rest of the screen updates instantly.
  - Tap two segments quickly in a row. The thumb retargets mid-slide instead of finishing the first slide.
  - Simulator → Debug → Slow Animations: confirm only the thumb moves.
  - With Reduce Motion on, the thumb jumps to the new segment.
- **Done when**: the build passes and only the thumb animates in all three pickers.
