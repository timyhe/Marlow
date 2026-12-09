# 005 — Share the app's animation timings as named values

- **Status**: DONE
- **Commit**: 6386969 (branch `custom-icons-and-motion`; code excerpts below are the source of truth)
- **Severity**: LOW
- **Category**: Cohesion & tokens
- **Estimated scope**: 5 files, ~15 one-line edits
- **Depends on**: 002, 003 and 004 must be DONE first. This plan rewrites lines they change.

## Problem

Every animation timing in the app is typed by hand at its call site. They nearly agree, but not quite: `spring(0.25, bounce 0)`, `snappy(duration: 0.25)` (which has a small built-in bounce), `easeOut(0.15)` and `spring(0.3, bounce 0)` all do the same jobs in different places. Nothing stops the next screen from inventing a sixth variant. Fonts and colors already live as shared values in `Marlow/App/Theme.swift`; motion should too.

## Target

### New values in `Marlow/App/Theme.swift`

Add this section at the end of the file:

```swift
// MARK: - Motion

extension Animation {
    /// Press feedback on buttons and cards. Lands within 100–160ms.
    static let marlowPress = Animation.spring(duration: 0.15, bounce: 0)
    /// Something moving to a new spot: selection tiles, the picker thumb, day and month pages, small pills.
    static let marlowMove = Animation.spring(duration: 0.25, bounce: 0)
    /// Toasts arriving. Toasts may run longer than other UI.
    static let marlowToast = Animation.spring(duration: 0.45, bounce: 0)
    /// Full-screen changes, like onboarding sliding away.
    static let marlowScreen = Animation.spring(duration: 0.5, bounce: 0)
    /// Reduce Motion stand-in for movement: a short fade.
    static let marlowFade = Animation.easeOut(duration: 0.2)
}
```

### Call sites to replace

Each "Expected now" string is what the line should contain once plans 002–004 are done. Search for it in the named file; line numbers are approximate.

| # | File (≈line) | Expected now | Replace with |
|---|---|---|---|
| 1 | `Marlow/Shared/Components.swift` (≈66, `PressableStyle`) | `.animation(.spring(duration: 0.15, bounce: 0)) { content in` | `.animation(.marlowPress) { content in` |
| 2 | `Marlow/Shared/Components.swift` (≈93, `PressScale`) | `.animation(.spring(duration: 0.15, bounce: 0)) { content in` | `.animation(.marlowPress) { content in` |
| 3 | `Marlow/Shared/Components.swift` (`SegmentedPicker`, end of body) | `.animation(reduceMotion ? nil : .spring(duration: 0.3, bounce: 0), value: selection)` | `.animation(reduceMotion ? nil : .marlowMove, value: selection)` |
| 4 | `Marlow/Activity/ActivityView.swift` (≈64) | `.animation(.snappy(duration: 0.25), value: store.selectedDate)` | `.animation(.marlowMove, value: store.selectedDate)` |
| 5 | `Marlow/Activity/ActivityView.swift` (`onEnded`, `else` branch) | `withAnimation(.spring(duration: 0.25, bounce: 0)) { dayDrag = 0 }` | `withAnimation(.marlowMove) { dayDrag = 0 }` |
| 6 | `Marlow/Activity/ActivityView.swift` (≈113) | `.animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.2, bounce: 0),` followed by `value: Calendar.current.isDateInToday(store.selectedDate))` | `.animation(reduceMotion ? .marlowFade : .marlowMove,` (keep the `value:` line) |
| 7 | `Marlow/Activity/ActivityView.swift` (≈115) | `.animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.2, bounce: 0),` followed by `value: showsNextTaskPill)` | `.animation(reduceMotion ? .marlowFade : .marlowMove,` (keep the `value:` line) |
| 8 | `Marlow/Activity/ActivityView.swift` (≈117) | `.animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.45, bounce: 0),` followed by `value: welcomePet?.id)` | `.animation(reduceMotion ? .marlowFade : .marlowToast,` (keep the `value:` line) |
| 9 | `Marlow/Activity/ActivityView.swift` (≈660, `CardButtonStyle`) | `.animation(.easeOut(duration: 0.15), value: configuration.isPressed)` | `.animation(.marlowPress, value: configuration.isPressed)` |
| 10 | `Marlow/Activity/ActivityView.swift` (≈715, `WeekStrip`) | `.animation(reduceMotion ? nil : .spring(duration: 0.25, bounce: 0), value: store.selectedDate)` | `.animation(reduceMotion ? nil : .marlowMove, value: store.selectedDate)` |
| 11 | `Marlow/Onboarding/CreatePetFlow.swift` (≈761) | `let animation = Animation.spring(duration: 0.25, bounce: 0)` | `let animation = Animation.marlowMove` |
| 12 | `Marlow/App/MarlowApp.swift` (≈40) | `.animation(.spring(duration: 0.5, bounce: 0), value: store.hasOnboarded)` | `.animation(.marlowScreen, value: store.hasOnboarded)` |

Note: row 11's line is in `Marlow/Shared/RangeCalendar.swift`, not CreatePetFlow.swift (corrected at execution).

**Intentional feel changes** (the only ones):
- #3: the picker thumb goes from 0.3s to 0.25s, matching the week-strip tile.
- #4: the day push loses `.snappy`'s small built-in bounce, so it matches the week-strip tile moving alongside it.
- #9: the card button press moves from an ease-out curve to an equivalent 0.15s no-bounce spring.

Everything else keeps its exact current value.

### Leave as they are (do NOT tokenize)

- Every bare `.snappy` (task completion, undo, toast dismiss, onboarding steps, week-strip scroll, age stepper, invite role). It is already a shared system preset, and moving it is a separate decision.
- `.interpolatingSpring(... initialVelocity: v)` in the day-swipe `onEnded` (it needs a per-gesture velocity).
- `.smooth(duration: 0.45)` (scroll to next task), `.easeOut(duration: 1.4)` (confetti), `.easeInOut(duration: 0.5)` (text cursor blink), `flip` in `JoinAndMeet.swift`, `SelectionPop`'s keyframes.

## Repo conventions to follow

- Shared values are static members on SwiftUI types in `Marlow/App/Theme.swift`, under a `// MARK: - <Section>` header. Exemplar: the colors section, `extension ShapeStyle where Self == Color { … }` at `Theme.swift:169-171`.
- Names use the `marlow` prefix (`Color.marlowOrange`, `Font.marlow(...)`, `MarlowHaptic.marlowPrimary`).

## Steps

1. Precondition: open `plans/README.md` and confirm 002, 003 and 004 are marked DONE. Also confirm row #1's "Expected now" string exists in `Components.swift`. If either check fails, STOP and report.
2. Append the `// MARK: - Motion` block from **Target** to the end of `Marlow/App/Theme.swift`.
3. Apply rows 1–12 of the table, one at a time. If any "Expected now" string isn't found exactly, STOP and report which row. Don't guess.
4. Run `grep -rnE "\.spring\(duration|easeOut\(duration: 0\.(15|2)\)" Marlow --include='*.swift'`. The only remaining hits should be the definitions in `Theme.swift` plus the "leave" items above.

## Boundaries

- Only the 12 listed lines and the new `Theme.swift` block change.
- Do NOT rename, add or tune any other value.
- Do NOT touch the items under "Leave as they are".
- No new files, no new dependencies.

## Verification

- **Mechanical**: `xcodebuild -project Marlow.xcodeproj -scheme Marlow -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/marlow-dd build -quiet; echo "exit=$?"` → `exit=0`. Then the grep from step 4.
- **Feel check** (simulator, Debug → Slow Animations on):
  - Tap between days in the week strip. The white tile and the day's content start and stop together, and neither overshoots.
  - Leave today. "Back to today" fades in. Scroll so the next task goes off screen; "Next task" fades in.
  - Press a task card, its Complete button, and the add-task tile. All three settle at the same speed.
  - Tap History filters. The thumb slides like the week-strip tile.
  - Everything else (toasts, onboarding steps, confetti) looks exactly as before.
- **Done when**: the build passes, the grep is clean, and the feel checks hold.
