# 003 — Bring press feedback into the 100–160ms range

- **Status**: TODO
- **Commit**: 746f2b6 (plus uncommitted working-tree changes at the time of writing; code excerpts below are the source of truth)
- **Severity**: LOW
- **Category**: Easing & duration
- **Estimated scope**: 1 file, 2 lines

## Problem

Two of the app's three press styles shrink on a 0.25s spring. Press feedback should land in 100–160ms. Past that, the shrink trails the finger and the tap feels soft. `CardPressStyle` (which uses `PressScale`) wraps every task card on the Activity screen (`Bouba/Activity/ActivityView.swift:560`), the most-tapped surface in the app. `PressableStyle` covers the add-task tile, photo tiles and several onboarding buttons.

The third style already gets this right: `CardButtonStyle` at `Bouba/Activity/ActivityView.swift:659-660` uses `.easeOut(duration: 0.15)`.

```swift
// Bouba/Shared/Components.swift:61-70 — current
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            // Animate only the press itself, so a selection that changes on release snaps instead of fading.
            .animation(.spring(duration: 0.25)) { content in
                content
                    .scaleEffect(configuration.isPressed ? 0.95 : 1)
                    .opacity(configuration.isPressed ? 0.8 : 1)
            }
    }
}
```

```swift
// Bouba/Shared/Components.swift:91-95 — current (inside private struct PressScale)
var body: some View {
    label
        .animation(.spring(duration: 0.25, bounce: 0)) { content in
            content.scaleEffect(shown ? 0.97 : 1)
        }
```

## Target

Both press styles use `.spring(duration: 0.15, bounce: 0)`. Nothing else changes: keep the scales (0.95 and 0.97), the 0.8 dim on `PressableStyle`, and `PressScale`'s 0.12s minimum hold. Comments in the code document those as deliberate.

```swift
.animation(.spring(duration: 0.15, bounce: 0)) { content in
```

## Repo conventions to follow

- Springs in this app are written `.spring(duration: X, bounce: 0)`, e.g. `Bouba/Activity/ActivityView.swift:715`.
- The scoped `.animation(_:) { content in … }` form is deliberate. It animates only the press, not selection changes that happen on release. Keep that form.

## Steps

1. In `Bouba/Shared/Components.swift`, in `struct PressableStyle`, replace `.animation(.spring(duration: 0.25)) { content in` with `.animation(.spring(duration: 0.15, bounce: 0)) { content in`.
2. In `private struct PressScale`, replace `.animation(.spring(duration: 0.25, bounce: 0)) { content in` with `.animation(.spring(duration: 0.15, bounce: 0)) { content in`.

## Boundaries

- Do NOT change scale values, the opacity dim, `minimumHold`, or the `onChange` logic in `PressScale`.
- Do NOT touch `CardButtonStyle` in `ActivityView.swift` (plan 005 consolidates it).
- Do NOT touch `SelectionPop` or `InstantSelectStyle`.
- If the code doesn't match, STOP and report.

## Verification

- **Mechanical**: `xcodebuild -project Bouba.xcodeproj -scheme Bouba -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/bouba-dd build -quiet; echo "exit=$?"` → `exit=0`.
- **Feel check** (on a **real iPhone** if possible; the simulator's mouse clicks don't feel like a finger):
  - Press and hold a task card on Activity. It shrinks to 0.97 almost instantly, without visibly easing in.
  - Quick-tap a task card while the page is still. You still see a brief shrink (the minimum hold still works).
  - Press the dashed "Add a task" tile (empty pet) or an onboarding photo button. It shrinks and dims immediately.
  - Simulator → Debug → Slow Animations: the press settles in roughly the same time as the card's "Complete" button press (`CardButtonStyle`, 0.15s).
- **Done when**: the build passes and both styles use `.spring(duration: 0.15, bounce: 0)`.
