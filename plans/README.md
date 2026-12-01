# Animation plans

Written from an animation audit of the Bouba iOS prototype (SwiftUI, iOS 26) on 2026-12-01, against commit `746f2b6` plus uncommitted working-tree changes. **Commit the working tree before handing these off.** Each plan quotes the code as it was when written, and tells the executor to stop if the code no longer matches.

Each plan is self-contained: give one file to any agent and it has everything it needs. When a plan lands, change its status here and in the plan file to DONE.

| # | Plan | Severity | Status |
|---|---|---|---|
| 001 | [Fade instead of slide when onboarding ends under Reduce Motion](001-onboarding-exit-reduce-motion.md) | MEDIUM | TODO |
| 002 | [Animate only the segmented picker's thumb](002-segmented-picker-scope-animation.md) | MEDIUM | TODO |
| 003 | [Bring press feedback into the 100–160ms range](003-press-feedback-duration.md) | LOW | TODO |
| 004 | [Day-swipe release: match the slide, carry the finger's speed](004-day-swipe-release.md) | MEDIUM | TODO |
| 005 | [Share the app's animation timings as named values](005-motion-tokens.md) | LOW | TODO |

## Recommended order

1. **001**, **002**, **003**: independent of each other, each a few lines. 001 can run alongside either of the others. 002 and 003 both edit `Components.swift` (different structs), so run them one after the other, or in separate worktrees and then merge.
2. **004**: one file, but needs a person to check it on a real iPhone before merging.
3. **005**: last. It rewrites lines that 002, 003 and 004 change, and checks that they're DONE before starting.

## Dependencies

- 005 → requires 002, 003, 004.
- No other dependencies.

## Not planned (from the audit)

- Optional: a short horizontal shake on the invite-code field when the code is wrong (`Bouba/Onboarding/JoinAndMeet.swift:68`). Additive, for a rare screen.
- Possibly fine, needs a device check rather than a plan: task completion animates with `.snappy` at its default length (`ActivityView.swift:271`), and the text cursor in the phone field fades in and out as it blinks.
