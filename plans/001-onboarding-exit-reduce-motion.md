# 001 — Fade instead of slide when onboarding ends under Reduce Motion

- **Status**: TODO
- **Commit**: 746f2b6 (plus uncommitted working-tree changes at the time of writing; code excerpts below are the source of truth)
- **Severity**: MEDIUM
- **Category**: Accessibility
- **Estimated scope**: 1 file, ~3 lines

## Problem

Finishing onboarding slides the whole Welcome flow down off the screen. It is the largest movement in the app, and it ignores the Reduce Motion setting. Every other large movement in the app (day pages, toasts, onboarding steps, month pages) already falls back to a fade when Reduce Motion is on.

```swift
// Bouba/App/BoubaApp.swift:22-40 — current
struct RootView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let _ = AlloFont.setContentSize(dynamicTypeSize)
        ZStack {
            // Finishing onboarding slides it down off the screen, revealing the Activity
            // screen already in place underneath. Replaying onboarding slides it back up.
            if store.hasOnboarded {
                MainTabView()
                    .transition(.identity)
            } else {
                WelcomeView()
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .animation(.spring(duration: 0.5, bounce: 0), value: store.hasOnboarded)
```

## Target

With Reduce Motion on, the Welcome flow fades out over the Activity screen (and fades back in when onboarding is replayed). With it off, nothing changes.

```swift
// target
WelcomeView()
    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
    .zIndex(1)
```

Keep `.animation(.spring(duration: 0.5, bounce: 0), value: store.hasOnboarded)` exactly as is. The 0.5s duration is within the full-screen/modal exception (up to 500ms).

## Repo conventions to follow

- Reduce Motion is read with `@Environment(\.accessibilityReduceMotion) private var reduceMotion`.
- Exemplar: `Bouba/Activity/ActivityView.swift:61` — `.transition(reduceMotion ? .opacity : .push(from: store.dateSlideEdge))`.

## Steps

1. In `Bouba/App/BoubaApp.swift`, inside `struct RootView`, add this property directly below `@Environment(\.dynamicTypeSize) private var dynamicTypeSize`:
   ```swift
   @Environment(\.accessibilityReduceMotion) private var reduceMotion
   ```
2. In the same struct, replace `.transition(.move(edge: .bottom))` on `WelcomeView()` with:
   ```swift
   .transition(reduceMotion ? .opacity : .move(edge: .bottom))
   ```
3. Update the comment above the `if` to:
   ```swift
   // Finishing onboarding slides it down off the screen (a fade with Reduce Motion), revealing the
   // Activity screen already in place underneath. Replaying onboarding brings it back the same way.
   ```

## Boundaries

- Do NOT touch `MainTabView()`'s `.transition(.identity)` or the `.animation(...)` line.
- Do NOT touch the `.fullScreenCover` below.
- Do NOT change any other file.
- If the code doesn't match the excerpt above, STOP and report instead of improvising.

## Verification

- **Mechanical**: from the repo root run
  `xcodebuild -project Bouba.xcodeproj -scheme Bouba -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/bouba-dd build -quiet; echo "exit=$?"` — expect `exit=0`. The project has no test target.
- **Feel check** (simulator):
  - Reduce Motion OFF: finish onboarding with "Try a sample pet". The Welcome flow still slides straight down off the screen.
  - Turn on Settings → Accessibility → Motion → Reduce Motion, then replay onboarding from the Me tab and finish it again. The Welcome flow fades out in place, with no vertical movement. Replaying fades it back in.
- **Done when**: the build passes and both checks above behave as described.
