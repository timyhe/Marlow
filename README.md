# Bouba — iOS prototype

SwiftUI, iOS 26 (Liquid Glass), no backend. All data is in memory and resets when the app relaunches.

## Run
1. Install Xcode 26 from the App Store.
2. Open `Bouba.xcodeproj`, pick an iPhone simulator, press ⌘R.
   (To run on a real device, set your Team under Signing & Capabilities.)

## What's in it
- **Onboarding**: sign up with a phone number and a texted 6-digit code (in the prototype any 6 digits work), then "I have a pet" (a 5-step profile setup that's mostly taps: species, name and photo, age and size, starter routine, vet and emergency permission) or "I'm caring for a pet" (enter an invite code, then swipe through "Meet Felix").
  Demo code: `FX7K2Q`. "Try a sample pet" skips straight to the app.
- **Activity**: pet switcher, ⚠️ emergency info, notifications, a week strip, a day summary (progress, what's up next, who's on duty or check in/out), **Must do** priority tasks in the owner's ranked order, then the **Routine** sorted by time.
  One tap completes a task. A toast then lets you attach a photo, a note, or a quick answer like "Ate it all" or "💧 Pee".
- **History**: a timeline of completions, photo updates and visits, with filters. You can also post an update with photos and a mood.
- **Pet profile**: about, must-not-eat, home access (codes hidden until tapped), vet. Owners can edit all of it and manage the care team.
- **Invite caretaker**: role (co-owner, pet sitter or regular sitter), access dates with early access, update preferences (completion alerts, photo frequency, check-ins) and permissions, then a share link.
- **Me**: a prototype toggle to view the app as Owner (Brian) or Caretaker (Andrew).

## Structure
```
Bouba/App         App entry, tabs, Allo font + colors
Bouba/Models      Data model + in-memory AppStore with sample data
Bouba/Activity    Activity screen, task cards, task detail/editor/rank sheets
Bouba/History     Timeline + post update
Bouba/Pet         Pet profile, edit, invite caretaker
Bouba/Me          Settings / role switcher
Bouba/Onboarding  Welcome, create pet, join + meet the pet
Bouba/Shared      Reusable components, emergency + notifications sheets
Bouba/Fonts       AlloVariable.ttf (registered at launch)
```

## Data model
The planned backend schema is `supabase/migrations/0001_data_model.sql`: people, pets, their relations (owner or sitter, invited or joined), daily care tasks and each task's occurrence on a day. It is the source of truth.
`Packages/PetCareCore` is a standalone Swift package with structs that mirror those tables column for column, and the values derived from them. Run its tests with `swift test --package-path Packages/PetCareCore`.
The app does not use either yet.

## Backend
The backend is the Supabase project `bouba` (the dev project).
`supabase/migrations/0002_backend.sql` adds everything on top of the tables:
- **Sign-in**: phone sign-in through Supabase Auth. The first confirmed sign-in links to the person with that number (someone already invited) or creates one.
- **Reads**: the app selects the tables directly. Row Level Security limits each person to their own pets, and an invited person sees only `my_invites()` until they accept.
- **Writes**: the app cannot write tables. Every change is one function, called with `rpc()`: `create_pet`, `update_pet`, `delete_pet`, `invite`, `accept_invite`, `set_role`, `remove_member`, `create_task`, `update_task`, `delete_task`, `claim`, `release`, `complete`, `set_completion_note`, `undo_completion`, `update_profile` and `delete_account`. Each checks who is calling, keeps the rules the tables cannot (a pet always has a joined owner, completions are never for a future day), and fails with a short code such as `last_owner`.
- **Photos**: a private `photos` bucket, with files at `pets/<pet id>/…` (owners write, the team reads) and `people/<person id>/…` (you write, people who can see you read).
- **Live updates**: Realtime is on for `pets`, `pet_relations`, `care_tasks` and `task_occurrences`.

To change it, add a migration and push it: `supabase link --project-ref qlubjvzgxsgffqrkqrns` once, then `supabase db push`.
