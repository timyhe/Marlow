# Backend handoff

Where the Supabase backend and the iOS app stand, and what's left to build. Current through migration `0007_reset_completion_time.sql` (December 2026).

## Read first

- `README.md` › Backend — what each migration adds, the RPC list, photo storage and Realtime.
- `supabase/migrations/` — the schema, policies, RPC names and permissions. Migrations are the contract: don't infer a signature from prose.
- `Marlow/Backend/Backend.swift` — the only file that imports Supabase.
- `Marlow/Models/AppStore.swift` — optimistic state, `write`/`attempt` with rollback and reload, and the app-facing write methods.
- `Packages/PetCareCore/Sources/PetCareCore/Models.swift` — Codable records that match the table columns.

Keep the boundary: reads are RLS-protected selects or RPCs, each logical write is one RPC, and nothing outside `Backend/` touches Supabase. Schema changes are new migrations only. A collaborator owns the backend, so check with the user before pushing one.

## What's connected

Every RPC in migrations 0001–0007 has a wrapper in `Backend.swift` and is used by the app:

| Area | RPCs | Notes |
| --- | --- | --- |
| Account | `update_profile`, `delete_account` | Phone sign-in and phone change go through Supabase Auth (`requestPhoneChange`/`confirmPhoneChange`); the `private.change_phone()` trigger from 0003 updates the person. |
| Pets | `create_pet` (with starter routine), `update_pet`, `delete_pet` | Color, vet permission and emergency contacts are sent. |
| Getting in | `set_home_access` | Read from `home_access` in the snapshot; RLS decides who gets a row. |
| Team | `invite`, `accept_invite`, `set_role`, `remove_member`, `set_sitter_terms` | Sitter dates and settings are sent as `terms`. |
| Tasks | `create_task`, `update_task`, `delete_task` | Includes repeat schedule (0004), time sensitivity, amount and reference photos. |
| Completions | `claim`, `release`, `complete`, `set_completion_details`, `set_completion_time`, `reset_completion_time`, `undo_completion` | Details are note, quick answer and up to three photos (0005). Done time can be changed and put back (0006–0007). |
| Updates | `post_update`, `delete_update` | Posts, arrivals and departures. |
| Notifications | `mark_notifications_seen` | The bell is built in `AppStore.notifications` from other people's completions (respecting `notify_on_complete`) and updates, compared against `notifications_seen_at`. |

`Backend.snapshot` loads pets, relations, people, live tasks, occurrences and updates from the last 60 days, `my_invites()` and home access. `Backend.changes()` listens to Realtime on the whole `public` schema, and `AppStore` reloads the snapshot when anything changes, so every team member sees each other's edits live.

`set_completion_note` from 0002 still exists in SQL but the app no longer calls it; `set_completion_details` replaced it.

## Still to build

### 1. Invite links (replaces phone-first invites)

The app still invites by phone and name: `InviteCaretakerSheet.swift` → `AppStore.invite` → `invite(pet_id, phone, name, role, terms)`, which creates a `people` row and a pending `pet_relations` row before the caretaker has joined. `my_invites()` finds invites through that pre-created person. There's no deep-link or universal-link handling in the app yet.

**Target flow.** The owner never enters a caretaker's name or phone. They pick the pet, role and any sitter terms, generate a link and share it from the share sheet. The recipient opens it (or installs the app first), enters their own name and phone, verifies, and explicitly joins that pet's team. Once accepted they're a normal member, subject to the same role, sitter-date and RLS rules.

**Why it needs a migration.** `pet_relations` requires a `person_id`, `my_invites()` keys off the caller's existing relation, and `invite` pre-creates the person from the owner's input. Suggested shape for a new invitation record and RPCs:

- An opaque high-entropy token in the URL; store only its digest.
- Bound to pet, creator, role and sitter terms; supports expiry and owner revocation.
- Redeemed atomically for the authenticated caller. Opening or previewing the URL must not reveal pet details or join anyone (messaging apps and browsers fetch links).
- No phone numbers, names or pet data in the URL. The verified phone comes from the Supabase session; the entered name is saved to the caller's own profile after verification.
- Explicit behavior for duplicate redemption and replay.

**Decide before building:**

- Reusable link or single-use; default lifetime.
- Whether owners can list and revoke active links; whether a caretaker can decline.
- Universal link on a domain (with a web fallback for people without the app) or a short code. No domain or associated-domains setup exists yet.
- What the not-installed fallback shows.
- Whether outstanding phone invites keep working during rollout or are migrated.

**App work.** Link routing that survives sign-in and onboarding (`JoinAndMeet.swift`, `MarlowApp.swift`), redeeming only after authentication and confirmation; a new invite sheet; replacing `AppStore.invite/accept` and `Backend.invite/acceptInvite`.

### 2. Owner pet edits as updates

`update_pet` changes the row silently. Caretakers should see an update when an owner edits the pet's information, saved atomically with the edit (one RPC, so neither can happen without the other). `pet_updates.kind` only allows `post`, `arrived` and `left`, so this needs a migration for a new kind (or equivalent). Decide which fields produce an update and use plain summaries ("Alex updated Luna's care details"); keep Getting in secrets and raw medical text out of update content. Realtime on `pet_updates` already delivers it, and `AppStore.notifications` would pick it up once `AppNotification` knows the new kind.

### 3. Needs a product decision first

- **History past 60 days:** `task_occurrences` and `pet_updates` already keep everything, but the snapshot only loads 60 days. Decide how far back screens need and whether older history loads on demand (paged by pet) instead of at launch.
- **Push notifications:** no device-token table, provider or delivery function exists. The bell only updates while the app is open. Needs requirements and backend ownership.
- **Care-note scanner:** `NoteScan.swift`/`NoteReader.swift` fill the create-pet draft, which saves through `create_pet`. Only add storage if the product needs to keep the scanned document.

## Rules to keep

- `update_pet` and the 0003 RPCs treat a null optional value as "leave unchanged". To clear something (like contacts), send an explicit empty value, or add a clearable contract in a migration.
- Photos live in the private `photos` bucket under `pets/<pet id>/…` (pet avatar), `care/<pet id>/…` (task and completion photos) and `people/<person id>/…` (profile). Use `Backend.photoPath(in:of:)`. Upload before the RPC and remove replaced files only after it succeeds.
- Completion details and done-time changes are only allowed for the person who completed it; SQL enforces this.
- Sitter dates limit membership and Getting in visibility in SQL. Don't rely on hiding things in the client.
- Errors come back as short codes (`not_allowed`, `wrong_day`, `last_owner`…). Use `AppStore.write`/`attempt` so a failure reloads the real state and shows the code.

## Checks

- Core model tests: `swift test --package-path Packages/PetCareCore`
- SQL tests (run as real signed-in users against the remote project, then roll back): `supabase db query --remote -f supabase/tests/<name>.sql`, with `smoke.sql`, `task_schedule.sql`, `colors_and_completion_photos.sql` and `completion_time.sql`.
- Linking and pushing migrations: see README › Backend. The CLI needs `supabase login` first.
