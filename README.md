# Bouba — iOS prototype

SwiftUI, iOS 26 (Liquid Glass), no backend yet.
The screens read and write through a repository; today it's an in-memory one seeded with sample pets, so everything resets when the app relaunches.

## Run
1. Install Xcode 26 from the App Store.
2. Open `PetCare.xcodeproj`, pick an iPhone simulator, press ⌘R.
   (To run on a real device, set your Team under Signing & Capabilities.)

## Project file (XcodeGen)
`PetCare.xcodeproj` is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen).
Never edit `PetCare.xcodeproj/project.pbxproj` by hand.
To add a target, setting, package or Info.plist key, edit `project.yml` and regenerate:

```bash
brew install xcodegen
xcodegen generate
```

New Swift files and assets inside `Bouba/` are picked up when you regenerate.
The generated project is committed, so you can still open it without installing XcodeGen, but commit it together with the `project.yml` change that produced it.

## What's in it
- **Onboarding**: sign up with a phone number and a texted 6-digit code (in the prototype any 6 digits work), then "I have a pet" (a 5-step profile setup that's mostly taps: species, name and photo, age and size, starter routine, vet and emergency permission) or "I'm caring for a pet" (enter an invite code, then swipe through "Meet Felix").
  Demo code: `FX7K2Q`. "Try a sample pet" skips straight to the app.
- **Activity**: pet switcher, ⚠️ emergency info, notifications, a week strip, a day summary (progress, what's up next, who's on duty or check in/out), **Must do** priority tasks in the owner's ranked order, then the **Routine** sorted by time.
  One tap completes a task. A toast then lets you attach a photo, a note, or a quick answer like "Ate it all" or "💧 Pee".
- **History**: a timeline of completions, photo updates and visits, with filters. You can also post an update with photos and a mood.
- **Pet profile**: about, must-not-eat, home access (codes hidden until tapped), vet. Owners can edit all of it and manage the care team.
  The door code, Wi-Fi and "Other" species are UI placeholders kept in app memory only: the data model deliberately never stores codes or passwords, and only knows cats and dogs.
- **Invite caretaker**: role (co-owner, pet sitter or regular sitter), access dates with early access, update preferences (completion alerts, photo frequency, check-ins) and permissions, then a share link.
- **Me**: a debug-only toggle to sign in as Brian or Andrew.
  What you see depends on your role for the selected pet: Brian owns Felix and is a regular sitter for Kayla's cat Mochi, so switching pets switches between the owner and sitter views. Andrew is pet-sitting Felix this week.

## Structure
```
Bouba/App         App entry, tabs, Allo font + colors
Bouba/Models      AppStore (screen state over the repository), read models, UI extensions on domain types
Bouba/Activity    Activity screen, task cards, task detail/editor/rank sheets
Bouba/History     Timeline + post update
Bouba/Pet         Pet profile, edit, invite caretaker
Bouba/Me          Settings / role switcher
Bouba/Onboarding  Welcome, create pet, join + meet the pet
Bouba/Shared      Reusable components, emergency + notifications sheets
Bouba/Fonts       AlloVariable.ttf (registered at launch)
PetCareUITests    Screenshot tour of the main screens
Packages/PetCareDomain  Value types and pure rules (schedules, late rules, roles, permissions); no UI
Packages/PetCareData    Repository protocols, in-memory repository, sample data
```

Designer-owned views live in `Bouba/`; models, data and rules live in the packages.

## Tests
```bash
swift test --package-path Packages/PetCareDomain
swift test --package-path Packages/PetCareData
```

CI (`.github/workflows/ci.yml`) runs both, regenerates the project, checks it matches what's committed, and builds the app for the simulator on every pull request.

To compare screens between two builds, run the screenshot tour and collect the PNGs:

```bash
TEST_RUNNER_SCREENSHOT_DIR=/tmp/petcare-shots xcodebuild test -project PetCare.xcodeproj -scheme PetCare -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```
