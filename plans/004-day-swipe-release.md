# 004 — Make the day-swipe release match the slide and carry the finger's speed

- **Status**: TODO
- **Commit**: 746f2b6 (plus uncommitted working-tree changes at the time of writing; code excerpts below are the source of truth)
- **Severity**: MEDIUM
- **Category**: Physicality / interruptibility
- **Estimated scope**: 1 file, ~12 lines
- **Needs a real-device feel check before merging.**

## Problem

On the Activity screen, the day's content follows your finger horizontally (`dayDrag`). When you let go, two things happen at once:

1. `dayDrag` springs back to 0 over **0.35s**.
2. If the swipe committed, the date changes and the content does a push transition over **0.25s** (`ActivityView.swift:64`).

There are two problems:

- **Mismatched durations.** The new day's push finishes at 0.25s, but the container offset is still settling until 0.35s, so the new content drifts the last few points after it seems to have landed.
- **Velocity dropped on cancel.** When a swipe doesn't commit and the content springs back, the spring starts from a standstill even if the finger was already moving back toward center. The return feels disconnected from the finger.

```swift
// Bouba/Activity/ActivityView.swift:76-99 — current
.gesture(HorizontalSwipe(
    onChanged: { dx in
        if !swiping { swiping = true }
        if neighborDay(for: dx) == nil {
            // No day that way: resist, and never arm.
            dayDrag = dx * 0.25
            swipeArmed = false
        } else {
            dayDrag = dx
            swipeArmed = abs(dx) > Self.swipeThreshold
        }
    },
    onEnded: { dx, speed in
        let flick = abs(dx) > 20 && abs(speed) > 600 && (dx < 0) == (speed < 0)
        let next = neighborDay(for: dx).flatMap { abs(dx) > Self.swipeThreshold || flick ? $0 : nil }
        withAnimation(.spring(duration: 0.35, bounce: 0)) { dayDrag = 0 }
        swipeArmed = false
        // Change the date just after the gesture callback, not inside it. …
        DispatchQueue.main.async {
            if let next { store.selectDate(next) }
            swiping = false
        }
    }))
```

`speed` is the pan's horizontal velocity in points per second (`recognizer.velocity(in:).x`, `ActivityView.swift:892`).

## Target

- **Commit** (`next != nil`): `dayDrag` returns with `.spring(duration: 0.25, bounce: 0)`, the same length as the push. No velocity is carried, because the push transition carries the motion in the swipe's direction. Feeding the finger's speed into `dayDrag` here would briefly pull the content backward.
- **Cancel** (`next == nil`): `dayDrag` returns with `.interpolatingSpring(duration: 0.25, bounce: 0, initialVelocity: v)`, where `v` is the finger's on-screen speed normalized to the distance left to travel:
  - on-screen speed = `speed`, or `speed * 0.25` when there is no neighbor day (that is the rubber-band factor used in `onChanged`)
  - `v = -onScreenSpeed / dayDrag`, clamped to `-8...8`
  - skip the velocity (use 0) when `abs(dayDrag) < 1`, to avoid dividing by ~0

`interpolatingSpring(duration:bounce:initialVelocity:)` takes velocity as a fraction of the total change per second. Positive means toward the target (0).

```swift
// target onEnded
onEnded: { dx, speed in
    let flick = abs(dx) > 20 && abs(speed) > 600 && (dx < 0) == (speed < 0)
    let next = neighborDay(for: dx).flatMap { abs(dx) > Self.swipeThreshold || flick ? $0 : nil }
    if next == nil, abs(dayDrag) >= 1 {
        // Springing back: keep the finger's speed so the return feels attached to it.
        // Velocity is a fraction of the remaining distance per second; positive heads toward 0.
        let onScreenSpeed = neighborDay(for: dx) == nil ? speed * 0.25 : speed
        let v = min(8, max(-8, Double(-onScreenSpeed / dayDrag)))
        withAnimation(.interpolatingSpring(duration: 0.25, bounce: 0, initialVelocity: v)) { dayDrag = 0 }
    } else {
        // Committing: same length as the day's push transition, so both land together.
        withAnimation(.spring(duration: 0.25, bounce: 0)) { dayDrag = 0 }
    }
    swipeArmed = false
    // … DispatchQueue.main.async block unchanged …
}
```

## Repo conventions to follow

- Springs are written `.spring(duration: X, bounce: 0)`, e.g. `ActivityView.swift:715`.
- The day push is `.animation(.snappy(duration: 0.25), value: store.selectedDate)` at `ActivityView.swift:64`. Leave it as is; plan 005 handles it.

## Steps

1. In `Bouba/Activity/ActivityView.swift`, in the `onEnded:` closure of `HorizontalSwipe`, replace the single line
   `withAnimation(.spring(duration: 0.35, bounce: 0)) { dayDrag = 0 }`
   with the `if next == nil, abs(dayDrag) >= 1 { … } else { … }` block from **Target**, exactly.
2. Leave `swipeArmed = false`, the comment and the `DispatchQueue.main.async` block exactly as they are, after the new block.

## Boundaries

- Do NOT change `flick`, `next`, `swipeThreshold`, `onChanged`, or `HorizontalSwipe` itself.
- Do NOT move `store.selectDate` out of `DispatchQueue.main.async`. The comment there explains a real bug it prevents.
- Do NOT touch the meet-the-pet card swipe in `JoinAndMeet.swift`. Its release also animates the cards underneath, so carrying velocity there would make them overshoot. It is out of scope.
- If the code doesn't match the excerpt, STOP and report.

## Verification

- **Mechanical**: `xcodebuild -project Bouba.xcodeproj -scheme Bouba -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/bouba-dd build -quiet; echo "exit=$?"` → `exit=0`.
- **Feel check**, on a **real iPhone** (gestures can't be judged with a mouse):
  - Commit a swipe slowly past the threshold and release. The new day slides in and stops dead, with no drift after it lands.
  - Flick quickly to the next day. Same: no drift after landing.
  - Drag about 60pt (below the threshold), then move the finger back toward center and release mid-motion. The content keeps going in the direction your finger was moving and settles without a pause at the moment you let go.
  - Drag about 60pt and release with the finger still. The content springs back as before.
  - At the last day in the strip (no neighbor), drag into the rubber band and release while moving back. The return is gentle, with no jump.
  - Turn on Simulator → Debug → Slow Animations and repeat the commit case. The container offset and the push finish together.
- **Done when**: the build passes and none of the checks above shows drift, a stall on release, or a jump. If the cancel case overshoots past center, lower the clamp from 8 to 4 and re-check. Report what you changed.
