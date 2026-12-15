# Marlow - iOS app

SwiftUI, iOS 26 (Liquid Glass), backed by the Supabase project `marlow`.

## Run
1. Install Xcode 26 from the App Store.
2. Open `Marlow.xcodeproj`, pick an iPhone simulator, press ⌘R.
   (To run on a real device, set your Team under Signing & Capabilities.)
3. Sign in with a test number: +1 555-555-0101 through 0110, code `111111`.
   Real numbers need Twilio set up under the project's Phone provider.

## What's in it
- **Sign-in**: a phone number and a texted code, then your name.
  After that, "I have a pet" (a profile setup that's mostly taps: species, name and photo or color, birthday and size, starter routine, vet and vet permission, and an optional invite) or "I'm caring for a pet" (your invites, then swipe through "Meet <pet>").
  Phones with Apple Intelligence can scan care notes to fill in the setup; the note is read on the phone and never uploaded.
- **Activity**: the pet's photo (opens the pets drawer), a date pill that opens a month calendar with sitters' dates, and the bell, then the day's routine sorted by time.
  Swipe sideways to change days; swipe in from the left edge for your pets.
  One tap completes a task; a toast then offers a quick answer, up to three photos and a note.
  A task's sheet lets you say "I'll do it" so nobody doubles up, and shows its amount, reference photos and recent history.
  Owners, and sitters they allow, add, edit and delete tasks from the orange + beside the tab bar.
  A task repeats daily, weekly or once, and can be marked time sensitive.
  The + also posts an update (photos, a mood, a note), and sitters who are asked to check in and out do it there.
  The bell lists what other people did and shared, with a dot for what's new.
  Everyone's changes show up live.
- **Pet profile**: about, must-not-eat, Getting in (address, entry, codes and Wi-Fi), vet, vet permission (with a call button for "Call me first"), emergency contacts to call, medical notes, and the care team.
  Owners edit all of it, invite people by phone number (then text them), set a sitter's dates, updates and permissions, change roles and remove people; anyone can leave.
  A sitter's access ends after their last day.
- **Me**: your name, photo and number (a new number is confirmed by text), your pets, the Getting in details your pets share, light or dark appearance, sign out, delete account.
- **Widget**: "Upcoming tasks" (small, medium, large) lists what's left today across your pets, soonest first, late ones in red. Its box completes a task as you, right from the home screen.
  The widget shares the app's sign-in through a keychain group (`Backend/SessionStorage.swift`), and the app asks it to reload whenever tasks or completions change.
- **Debug panel** (development builds): swipe in from the right edge to switch the Activity header, the tab bar's + and the icon style, and to add the sample pets Felix and Mochi to your account.

## Structure
```
Marlow/App         App entry, root (launch, sign-in or app), tabs, Allo font + colors
Marlow/Backend     The only code that talks to Supabase: sign-in, reads, one call per write, photos, live changes
Marlow/Models      AppStore (loaded data, instant changes that roll back if refused) and labels for PetCareCore's types
Marlow/Activity    Activity screen, header calendar, task cards, task detail/editor/note sheets
Marlow/Pet         Pet profile, edit, invite, care team member, pets drawer, leave or delete
Marlow/Me          Profile, pets, invites, sign out, delete account
Marlow/Onboarding  Welcome, phone sign-in, name, create pet, invites + meet the pet
Marlow/Shared      Reusable components, edge swipes, date range calendar
Marlow/Debug       The debug panel
Marlow/Fonts       AlloVariable.ttf (registered at launch)
MarlowWidget       The Upcoming tasks widget and its Complete intent; it also compiles Backend, Theme, the task-kind labels and ColorIcons from Marlow/
```

## Data model
The planned backend schema is `supabase/migrations/0001_data_model.sql`: people, pets, their relations (owner or sitter, invited or joined), daily care tasks and each task's occurrence on a day. It is the source of truth.
`Packages/PetCareCore` is a standalone Swift package with structs that mirror those tables column for column, and the values derived from them. Run its tests with `swift test --package-path Packages/PetCareCore`.
The app uses PetCareCore's types directly, so what it decodes is exactly what the tables hold.

## Backend
The backend is the Supabase project `marlow` (the dev project).
`supabase/migrations/0002_backend.sql` adds everything on top of the tables:
- **Sign-in**: phone sign-in through Supabase Auth. The first confirmed sign-in links to the person with that number (someone already invited) or creates one.
- **Reads**: the app selects the tables directly. Row Level Security limits each person to their own pets, and an invited person sees only `my_invites()` until they accept.
- **Writes**: the app cannot write tables. Every change is one function, called with `rpc()`: `create_pet`, `update_pet`, `delete_pet`, `invite`, `accept_invite`, `set_role`, `remove_member`, `create_task`, `update_task`, `delete_task`, `claim`, `release`, `complete`, `set_completion_note`, `undo_completion`, `update_profile` and `delete_account`, plus from 0003 on `set_home_access`, `set_sitter_terms`, `set_completion_details`, `post_update`, `delete_update` and `mark_notifications_seen`. Each checks who is calling, keeps the rules the tables cannot (a pet always has a joined owner, completions are never for a future day), and fails with a short code such as `last_owner`.
- **Photos**: a private `photos` bucket, with files at `pets/<pet id>/…` (owners write, the team reads) and `people/<person id>/…` (you write, people who can see you read).
- **Live updates**: Realtime is on for `pets`, `pet_relations`, `care_tasks`, `task_occurrences`, `people`, `home_access` and `pet_updates`.

`supabase/migrations/0003_features.sql` adds vet permission, emergency contacts and a color on pets; amounts and photos on tasks; answers and photos on completions; sitter dates, settings and permissions (access ends after a sitter's last day); Getting in, which fewer people can read than the pet; updates and check-ins; and when each person last read notifications.
Its new function parameters are optional, and leaving one out of an update keeps what's saved.
`supabase/migrations/0004_task_schedule.sql` lets a task repeat daily, weekly (on one weekday) or once (on one day).
Claims and completions are refused with `not_scheduled` on a day the task doesn't happen.
`supabase/migrations/0005_colors_and_completion_photos.sql` allows ten avatar colors and up to three photos on a completion.
`supabase/migrations/0006_completion_time.sql` lets whoever completed a task change its done time (`set_completion_time`), marked as set by hand.
`supabase/migrations/0007_reset_completion_time.sql` keeps the time it was first ticked off, so `reset_completion_time` can put it back; undoing a completion clears both.
`supabase/tests/` has scripts that check these as real signed-in users and roll everything back, such as `supabase db query --remote -f supabase/tests/smoke.sql` for the core flow from sign-in to completing a task.

Push notifications aren't set up: the bell only updates while the app is open.

To change it, add a migration and push it: `supabase link --project-ref qlubjvzgxsgffqrkqrns` once, then `supabase db push`.
