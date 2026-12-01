-- The backend: who is signed in, what each person can read, and one function per write.
--
-- The app reads the tables through the Data API, filtered by the policies below. It cannot
-- insert, update or delete rows itself: every change goes through a function in the "Writes"
-- section, which checks who is calling and keeps the rules from 0001 that the tables cannot
-- enforce. Each write locks the pet it touches before checking anything, so two changes to
-- the same pet run one after the other and never act on a stale read.
--
-- Errors are raised with a short code as the message, such as 'last_owner', for the app to map.

create schema private;   -- not exposed by the Data API
grant usage on schema private to authenticated;


-- Identity ------------------------------------------------------------------------------------

-- Which person each sign-in is. A person with no row here has never signed in: someone an
-- owner invited by phone who has not used the app yet.
create table private.accounts (
  auth_user_id uuid primary key references auth.users on delete cascade,
  person_id    uuid not null unique references public.people
);

-- The signed-in person, or null.
create function private.me() returns uuid
language sql stable security definer set search_path = '' as $$
  select person_id from private.accounts where auth_user_id = auth.uid()
$$;

create function private.require_me() returns uuid
language plpgsql stable set search_path = '' as $$
declare
  me uuid := private.me();
begin
  if me is null then raise exception 'not_signed_in'; end if;
  return me;
end $$;

-- When a phone number is first confirmed, link the sign-in to the live person with that
-- number (someone already invited), or create one. Supabase stores the number without "+".
create function private.link_account() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  number text := '+' || ltrim(new.phone, '+');
  person uuid;
begin
  if new.phone_confirmed_at is null
     or exists (select 1 from private.accounts a where a.auth_user_id = new.id) then
    return new;
  end if;
  select p.id into person from public.people p where p.phone = number and p.deleted_at is null;
  if person is null then
    insert into public.people (phone) values (number) returning id into person;
  end if;
  insert into private.accounts (auth_user_id, person_id) values (new.id, person);
  return new;
end $$;

create trigger link_account
  after insert or update of phone_confirmed_at on auth.users
  for each row execute function private.link_account();

-- A person's phone is how they are invited and found. Changing it would need merging with any
-- invited person who has the new number, which the app does not offer, so it is refused.
create function private.refuse_phone_change() returns trigger
language plpgsql set search_path = '' as $$
begin
  raise exception 'phone_change_not_supported';
end $$;

create trigger refuse_phone_change
  before update of phone on auth.users
  for each row when (old.phone_confirmed_at is not null and old.phone is distinct from new.phone)
  execute function private.refuse_phone_change();


-- Access helpers ------------------------------------------------------------------------------

-- These run as their owner so policies on pet_relations can use them without recursing.

create function private.is_member(pet uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.pet_relations r
                 where r.pet_id = pet and r.person_id = private.me() and r.joined_at is not null)
$$;

create function private.is_owner(pet uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.pet_relations r
                 where r.pet_id = pet and r.person_id = private.me() and r.joined_at is not null
                   and r.role = 'owner')
$$;

create function private.is_invited(pet uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.pet_relations r
                 where r.pet_id = pet and r.person_id = private.me() and r.joined_at is null)
$$;

-- You can see yourself, anyone on or invited to your pets, anyone who invited someone to or did
-- a task for your pets (so history keeps names after they leave), and whoever invited you.
create function private.can_see_person(who uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select who = private.me()
    or exists (select 1 from public.pet_relations r
               where who in (r.person_id, r.invited_by) and private.is_member(r.pet_id))
    or exists (select 1 from public.pet_relations r
               where r.person_id = private.me() and r.invited_by = who)
    or exists (select 1 from public.task_occurrences o
               join public.care_tasks t on t.id = o.task_id
               where who in (o.claimed_by, o.completed_by) and private.is_member(t.pet_id))
$$;

-- Photos live at "pets/<pet id>/<file>" and "people/<person id>/<file>".
create function private.photo_owner(path text, folder text) returns uuid
language plpgsql immutable set search_path = '' as $$
declare
  parts text[] := string_to_array(path, '/');
begin
  if cardinality(parts) <> 3 or parts[1] <> folder or parts[3] = ''
     or parts[2] !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
    return null;
  end if;
  return parts[2]::uuid;
end $$;

create function private.can_access_photo(path text, for_write boolean) returns boolean
language sql stable security definer set search_path = '' as $$
  select coalesce(
    case
      when private.photo_owner(path, 'pets') is not null then
        case when for_write then private.is_owner(private.photo_owner(path, 'pets'))
             else private.is_member(private.photo_owner(path, 'pets'))
                  or private.is_invited(private.photo_owner(path, 'pets')) end
      when private.photo_owner(path, 'people') is not null then
        case when for_write then private.photo_owner(path, 'people') = private.me()
             else private.can_see_person(private.photo_owner(path, 'people')) end
    end, false)
$$;


-- Write helpers -------------------------------------------------------------------------------

-- Locks the pet so changes to it run one at a time, then checks the caller's standing.
create function private.lock_pet(pet uuid) returns void
language plpgsql set search_path = '' as $$
begin
  perform 1 from public.pets p where p.id = pet for update;
  if not found then raise exception 'pet_not_found'; end if;
end $$;

create function private.lock_pet_as_member(pet uuid) returns void
language plpgsql set search_path = '' as $$
begin
  perform private.lock_pet(pet);
  if not private.is_member(pet) then raise exception 'not_a_member'; end if;
end $$;

create function private.lock_pet_as_owner(pet uuid) returns void
language plpgsql set search_path = '' as $$
begin
  perform private.lock_pet(pet);
  if not private.is_owner(pet) then raise exception 'not_an_owner'; end if;
end $$;

-- True when someone other than `who` is a joined owner of the pet.
create function private.has_other_owner(pet uuid, who uuid) returns boolean
language sql stable set search_path = '' as $$
  select exists (select 1 from public.pet_relations r
                 where r.pet_id = pet and r.person_id <> who and r.role = 'owner'
                   and r.joined_at is not null)
$$;

-- Locks the task's pet as a member and returns the task, which must not be deleted.
create function private.lock_live_task(task uuid) returns public.care_tasks
language plpgsql set search_path = '' as $$
declare
  t public.care_tasks;
begin
  select * into t from public.care_tasks ct where ct.id = task;
  if not found then raise exception 'task_not_found'; end if;
  perform private.lock_pet_as_member(t.pet_id);
  select * into t from public.care_tasks ct where ct.id = task;   -- as of the lock
  if t.deleted_at is not null then raise exception 'task_deleted'; end if;
  return t;
end $$;

-- An occurrence's day is on or after the day the task was created, and a completion is never
-- for a day that has not started yet. Both are days in the pet's time zone.
create function private.check_day(t public.care_tasks, day date, completing boolean) returns void
language plpgsql stable set search_path = '' as $$
declare
  zone text := (select p.time_zone from public.pets p where p.id = t.pet_id);
begin
  if day < (t.created_at at time zone zone)::date then raise exception 'before_task_created'; end if;
  if completing and day > (now() at time zone zone)::date then raise exception 'future_day'; end if;
end $$;

create function private.check_pet(name text, time_zone text, notes jsonb) returns void
language plpgsql stable set search_path = '' as $$
begin
  if coalesce(btrim(name), '') = '' then raise exception 'name_required'; end if;
  if not exists (select 1 from pg_catalog.pg_timezone_names z where z.name = time_zone) then
    raise exception 'invalid_time_zone';
  end if;
  if jsonb_typeof(notes) is distinct from 'array' or exists (
       select 1 from jsonb_array_elements(notes) n
       where jsonb_typeof(n) <> 'object' or jsonb_typeof(n -> 'title') is distinct from 'string'
          or jsonb_typeof(n -> 'body') is distinct from 'string') then
    raise exception 'invalid_notes';
  end if;
end $$;

-- Removes invited people who never signed in and are no longer invited anywhere.
create function private.remove_orphans() returns void
language sql set search_path = '' as $$
  delete from public.people p
  where p.deleted_at is null
    and not exists (select 1 from private.accounts a where a.person_id = p.id)
    and not exists (select 1 from public.pet_relations r where p.id in (r.person_id, r.invited_by))
    and not exists (select 1 from public.task_occurrences o where p.id in (o.claimed_by, o.completed_by))
$$;

-- Removes a person's claims that were never completed, on one pet or (when pet is null) all.
create function private.release_open_claims(who uuid, pet uuid) returns void
language sql set search_path = '' as $$
  delete from public.task_occurrences o
  using public.care_tasks t
  where t.id = o.task_id and (pet is null or t.pet_id = pet)
    and o.claimed_by = who and o.completed_by is null
$$;


-- Reads ---------------------------------------------------------------------------------------

revoke all on public.people, public.pets, public.pet_relations, public.care_tasks,
              public.task_occurrences from anon, authenticated;
grant select on public.people, public.pets, public.pet_relations, public.care_tasks,
                public.task_occurrences to authenticated;

alter table public.people           enable row level security;
alter table public.pets             enable row level security;
alter table public.pet_relations    enable row level security;
alter table public.care_tasks       enable row level security;
alter table public.task_occurrences enable row level security;

create policy "visible people" on public.people for select to authenticated
  using (private.can_see_person(id));

-- An invited person sees their invite row but not the pet; see my_invites().
create policy "members see their pets" on public.pets for select to authenticated
  using (private.is_member(id));

create policy "members see the team, invitees their invite" on public.pet_relations
  for select to authenticated
  using (private.is_member(pet_id) or person_id = private.me());

-- Deleted tasks stay visible so history can show what was done.
create policy "members see the routine" on public.care_tasks for select to authenticated
  using (private.is_member(pet_id));

create policy "members see occurrences" on public.task_occurrences for select to authenticated
  using (private.is_member((select t.pet_id from public.care_tasks t where t.id = task_id)));

-- What an invited person may see before joining: enough for "Meet <pet>".
create function public.my_invites()
returns table (pet_id uuid, pet_name text, species text, breed text, photo_path text,
               role text, invited_by uuid, invited_by_name text, invited_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select p.id, p.name, p.species, p.breed, p.photo_path,
         r.role, r.invited_by, coalesce(i.name, ''), r.created_at
  from public.pet_relations r
  join public.pets p on p.id = r.pet_id
  left join public.people i on i.id = r.invited_by
  where r.person_id = private.me() and r.joined_at is null
  order by r.created_at
$$;


-- Writes: you ---------------------------------------------------------------------------------

create function public.update_profile(name text, photo_path text) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
begin
  if coalesce(btrim(name), '') = '' then raise exception 'name_required'; end if;
  if photo_path is not null and private.photo_owner(photo_path, 'people') is distinct from me then
    raise exception 'invalid_photo_path';
  end if;
  update public.people p set name = btrim(name), photo_path = photo_path where p.id = me;
end $$;

-- Deletes the caller's account in one step. Pets they are the only joined owner of are deleted;
-- their other relations and open claims are removed; their row is emptied but kept, so history
-- that points at it still resolves. Photos in storage are left for the app to delete first.
create function public.delete_account() returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := private.require_me();
  pet uuid;
begin
  for pet in select r.pet_id from public.pet_relations r where r.person_id = me order by r.pet_id loop
    perform private.lock_pet(pet);
    if private.is_owner(pet) and not private.has_other_owner(pet, me) then
      delete from public.pets p where p.id = pet;
    end if;
  end loop;
  perform private.release_open_claims(me, null);
  delete from public.pet_relations r where r.person_id = me;
  update public.people p
    set phone = null, name = '', photo_path = null, deleted_at = now()
    where p.id = me;
  perform private.remove_orphans();
  delete from auth.users u where u.id = auth.uid();   -- also removes the accounts row
end $$;


-- Writes: pets --------------------------------------------------------------------------------

-- Creates a pet with the caller as its owner and its starter routine, all at once.
-- `routine` is an array of {kind, title, instructions, due_time}. The photo is added after,
-- with update_pet, since its path needs the pet's id.
create function public.create_pet(
  name text, species text, breed text, born_on date, size text, time_zone text,
  must_not_eat text[], medical text, notes jsonb, vet_clinic text, vet_phone text,
  vet_address text, routine jsonb
) returns uuid
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  pet uuid;
begin
  perform private.check_pet(name, time_zone, notes);
  if jsonb_typeof(routine) is distinct from 'array' then raise exception 'invalid_routine'; end if;
  if exists (select 1 from jsonb_to_recordset(routine) as t (title text)
             where coalesce(btrim(t.title), '') = '') then
    raise exception 'title_required';
  end if;
  insert into public.pets (name, species, breed, born_on, size, time_zone, must_not_eat, medical,
                           notes, vet_clinic, vet_phone, vet_address)
  values (btrim(name), species, btrim(breed), date_trunc('month', born_on)::date, size, time_zone,
          must_not_eat, medical, notes, vet_clinic, vet_phone, vet_address)
  returning id into pet;
  insert into public.pet_relations (pet_id, person_id, role, joined_at)
  values (pet, me, 'owner', now());
  insert into public.care_tasks (pet_id, kind, title, instructions, due_time)
  select pet, t.kind, btrim(t.title), coalesce(t.instructions, ''),
         date_trunc('minute', t.due_time)::time
  from jsonb_to_recordset(routine) as t (kind text, title text, instructions text, due_time time);
  return pet;
end $$;

-- Replaces the pet's editable fields with the values given.
create function public.update_pet(
  pet_id uuid, name text, species text, breed text, born_on date, size text, time_zone text,
  photo_path text, must_not_eat text[], medical text, notes jsonb, vet_clinic text,
  vet_phone text, vet_address text
) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
begin
  perform private.lock_pet_as_owner(pet_id);
  perform private.check_pet(name, time_zone, notes);
  if photo_path is not null and private.photo_owner(photo_path, 'pets') is distinct from pet_id then
    raise exception 'invalid_photo_path';
  end if;
  update public.pets p
    set name = btrim(name), species = species, breed = btrim(breed),
        born_on = date_trunc('month', born_on)::date, size = size, time_zone = time_zone,
        photo_path = photo_path, must_not_eat = must_not_eat, medical = medical, notes = notes,
        vet_clinic = vet_clinic, vet_phone = vet_phone, vet_address = vet_address
    where p.id = pet_id;
end $$;

-- Deletes the pet with its team, routine and history.
create function public.delete_pet(pet_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
begin
  perform private.lock_pet_as_owner(pet_id);
  delete from public.pets p where p.id = pet_id;
  perform private.remove_orphans();
end $$;


-- Writes: care team ---------------------------------------------------------------------------

-- Invites a phone number to the pet. Someone who has not signed up yet is created with the
-- name given, and finds the invite when they first sign in. Returns the person's id.
create function public.invite(pet_id uuid, phone text, name text, role text) returns uuid
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  who uuid;
begin
  perform private.lock_pet_as_owner(pet_id);
  if coalesce(phone, '') !~ '^\+[1-9][0-9]{7,14}$' then raise exception 'invalid_phone'; end if;
  select p.id into who from public.people p where p.phone = phone and p.deleted_at is null;
  if who is null then
    insert into public.people (phone, name) values (phone, btrim(coalesce(name, ''))) returning id into who;
  elsif exists (select 1 from public.pet_relations r where r.pet_id = pet_id and r.person_id = who) then
    raise exception 'already_on_team';
  end if;
  insert into public.pet_relations (pet_id, person_id, role, invited_by)
  values (pet_id, who, role, me);
  return who;
end $$;

create function public.accept_invite(pet_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
begin
  perform private.lock_pet(pet_id);
  update public.pet_relations r set joined_at = now()
    where r.pet_id = pet_id and r.person_id = me and r.joined_at is null;
  if not found then raise exception 'no_invite'; end if;
end $$;

-- Changes someone's role. The pet always keeps a joined owner.
create function public.set_role(pet_id uuid, person_id uuid, role text) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  rel public.pet_relations;
begin
  perform private.lock_pet_as_owner(pet_id);
  select * into rel from public.pet_relations r where r.pet_id = pet_id and r.person_id = person_id;
  if not found then raise exception 'not_on_team'; end if;
  if rel.role = 'owner' and rel.joined_at is not null and role <> 'owner'
     and not private.has_other_owner(pet_id, person_id) then
    raise exception 'last_owner';
  end if;
  update public.pet_relations r set role = role where r.pet_id = pet_id and r.person_id = person_id;
end $$;

-- Removes someone from the pet: an owner removing a member or withdrawing an invite, or anyone
-- leaving or declining for themselves. Their open claims on the pet are released. The last
-- joined owner cannot leave; they delete the pet instead.
create function public.remove_member(pet_id uuid, person_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  rel public.pet_relations;
begin
  perform private.lock_pet(pet_id);
  if person_id <> me and not private.is_owner(pet_id) then raise exception 'not_an_owner'; end if;
  select * into rel from public.pet_relations r where r.pet_id = pet_id and r.person_id = person_id;
  if not found then raise exception 'not_on_team'; end if;
  if rel.role = 'owner' and rel.joined_at is not null
     and not private.has_other_owner(pet_id, person_id) then
    raise exception 'last_owner';
  end if;
  perform private.release_open_claims(person_id, pet_id);
  delete from public.pet_relations r where r.pet_id = pet_id and r.person_id = person_id;
  perform private.remove_orphans();
end $$;


-- Writes: routine -----------------------------------------------------------------------------

create function public.create_task(pet_id uuid, kind text, title text, instructions text,
                                   due_time time) returns uuid
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  task uuid;
begin
  perform private.lock_pet_as_owner(pet_id);
  if coalesce(btrim(title), '') = '' then raise exception 'title_required'; end if;
  insert into public.care_tasks (pet_id, kind, title, instructions, due_time)
  values (pet_id, kind, btrim(title), instructions, date_trunc('minute', due_time)::time)
  returning id into task;
  return task;
end $$;

create function public.update_task(task_id uuid, kind text, title text, instructions text,
                                   due_time time) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  t public.care_tasks := private.lock_live_task(task_id);
begin
  if not private.is_owner(t.pet_id) then raise exception 'not_an_owner'; end if;
  if coalesce(btrim(title), '') = '' then raise exception 'title_required'; end if;
  update public.care_tasks ct
    set kind = kind, title = btrim(title), instructions = instructions,
        due_time = date_trunc('minute', due_time)::time
    where ct.id = task_id;
end $$;

-- Takes the task out of the routine. Completions stay for history; claims nobody completed go.
create function public.delete_task(task_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  t public.care_tasks := private.lock_live_task(task_id);
begin
  if not private.is_owner(t.pet_id) then raise exception 'not_an_owner'; end if;
  update public.care_tasks ct set title = '', instructions = '', deleted_at = now() where ct.id = task_id;
  delete from public.task_occurrences o where o.task_id = task_id and o.completed_by is null;
end $$;


-- Writes: doing the work ----------------------------------------------------------------------

-- Claims a task for a day ("I'll do it"). Any day from the task's first day on, including ahead.
create function public.claim(task_id uuid, day date) returns public.task_occurrences
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  t public.care_tasks := private.lock_live_task(task_id);
  o public.task_occurrences;
begin
  perform private.check_day(t, day, false);
  select * into o from public.task_occurrences x where x.task_id = task_id and x.day = day;
  if not found then
    insert into public.task_occurrences (task_id, day, claimed_by, claimed_at)
    values (task_id, day, me, now()) returning * into o;
  elsif o.completed_by is not null then
    raise exception 'already_completed';
  elsif o.claimed_by <> me then
    raise exception 'already_claimed';
  end if;
  return o;
end $$;

-- Gives up a claim that has not been completed. The claimer or an owner can.
create function public.release(task_id uuid, day date) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  t public.care_tasks := private.lock_live_task(task_id);
  o public.task_occurrences;
begin
  select * into o from public.task_occurrences x where x.task_id = task_id and x.day = day;
  if not found or o.claimed_by is null then raise exception 'not_claimed'; end if;
  if o.completed_by is not null then raise exception 'already_completed'; end if;
  if o.claimed_by <> me and not private.is_owner(t.pet_id) then raise exception 'not_allowed'; end if;
  delete from public.task_occurrences x where x.task_id = task_id and x.day = day;
end $$;

-- Marks a task done for a day, by any member, whoever claimed it. Repeating it is harmless.
create function public.complete(task_id uuid, day date, note text default '')
returns public.task_occurrences
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  t public.care_tasks := private.lock_live_task(task_id);
  o public.task_occurrences;
begin
  perform private.check_day(t, day, true);
  select * into o from public.task_occurrences x where x.task_id = task_id and x.day = day;
  if not found then
    insert into public.task_occurrences (task_id, day, completed_by, completed_at, note)
    values (task_id, day, me, now(), btrim(coalesce(note, ''))) returning * into o;
  elsif o.completed_by = me then
    null;
  elsif o.completed_by is not null then
    raise exception 'already_completed';
  else
    update public.task_occurrences x
      set completed_by = me, completed_at = now(), note = btrim(coalesce(note, ''))
      where x.task_id = task_id and x.day = day
      returning * into o;
  end if;
  return o;
end $$;

-- Changes the note on a completion. Only the person who completed it can.
create function public.set_completion_note(task_id uuid, day date, note text)
returns public.task_occurrences
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  t public.care_tasks := private.lock_live_task(task_id);
  o public.task_occurrences;
begin
  select * into o from public.task_occurrences x where x.task_id = task_id and x.day = day;
  if not found or o.completed_by is null then raise exception 'not_completed'; end if;
  if o.completed_by <> me then raise exception 'not_allowed'; end if;
  update public.task_occurrences x set note = btrim(coalesce(note, ''))
    where x.task_id = task_id and x.day = day
    returning * into o;
  return o;
end $$;

-- Takes back a completion. The person who completed it or an owner can. A claim stays.
create function public.undo_completion(task_id uuid, day date) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  t public.care_tasks := private.lock_live_task(task_id);
  o public.task_occurrences;
begin
  select * into o from public.task_occurrences x where x.task_id = task_id and x.day = day;
  if not found or o.completed_by is null then raise exception 'not_completed'; end if;
  if o.completed_by <> me and not private.is_owner(t.pet_id) then raise exception 'not_allowed'; end if;
  if o.claimed_by is null then
    delete from public.task_occurrences x where x.task_id = task_id and x.day = day;
  else
    update public.task_occurrences x set completed_by = null, completed_at = null, note = ''
      where x.task_id = task_id and x.day = day;
  end if;
end $$;


-- Function access -----------------------------------------------------------------------------

-- Only signed-in people call functions. Internal helpers are callable only where a policy or
-- function needs them; the private schema is never reachable through the Data API.
revoke execute on all functions in schema public, private from public, anon, authenticated;
grant execute on all functions in schema public to authenticated;
grant execute on function private.me(), private.is_member(uuid), private.is_owner(uuid),
  private.is_invited(uuid), private.can_see_person(uuid), private.photo_owner(text, text),
  private.can_access_photo(text, boolean)
  to authenticated;


-- Photos --------------------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', false, 10485760, array['image/jpeg', 'image/png', 'image/heic']);

create policy "read photos" on storage.objects for select to authenticated
  using (bucket_id = 'photos' and private.can_access_photo(name, false));
create policy "add photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and private.can_access_photo(name, true));
create policy "replace photos" on storage.objects for update to authenticated
  using (bucket_id = 'photos' and private.can_access_photo(name, true))
  with check (bucket_id = 'photos' and private.can_access_photo(name, true));
create policy "delete photos" on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and private.can_access_photo(name, true));


-- Live updates --------------------------------------------------------------------------------

-- Realtime sends each change only to people whose read policies allow the row.
alter publication supabase_realtime
  add table public.pets, public.pet_relations, public.care_tasks, public.task_occurrences;
