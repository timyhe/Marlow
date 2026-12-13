# Marlow

SwiftUI iOS app (iOS 26+) on Supabase. README.md explains features, folders, data model and backend, so read the section you need instead of searching the code.

## Before UI work
- Read DESIGN.md and design/ICONS.md first. Colors come from `App/Theme.swift` tokens; motion uses `Animation.marlow*` springs; haptics go through `Haptics`.
- After UI changes, run `scripts/design-check.sh`.

## Build and run
- Build: `xcodebuild -project Marlow.xcodeproj -scheme Marlow -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -quiet build`
- Bundle id `com.prototype.marlow`. Test sign-in: +1 555-555-0101 to 0110, code `111111`.
- Core tests: `swift test --package-path Packages/PetCareCore`
- The debug panel (swipe in from the right edge) switches variants without code changes.

## Checking visual changes (keeps usage down)
- Make every requested change first, build once, then take **one** screenshot of the affected screen. Don't screenshot between small edits.
- Take another only if something looks wrong or the user asks. Prefer reading the layout as text over extra screenshots.
- Don't re-read screenshots or images already in the conversation.

## Backend
- Only `Backend/` talks to Supabase. Writes are `rpc()` functions, never direct table writes.
- Schema changes are new files in `supabase/migrations/`. A collaborator owns the backend: check with the user before pushing a migration.

## Git
- Work on a branch and open a PR; never push to `main` unless told to.
- While iterating on design, leave changes uncommitted until the user asks to commit.
