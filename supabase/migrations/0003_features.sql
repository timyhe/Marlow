-- Care details, sitter terms, home access, updates, notifications and phone changes.
--
-- Builds made before this migration keep working: they ignore the new columns, and the functions
-- they call take the new parameters as optional. An optional parameter left out of an update
-- means "leave it as it is", so an older build never erases what a newer one saved.


-- Columns and tables --------------------------------------------------------------------------

alter table public.pets
  add column color          text check (color in ('orange','pink','purple','blue','teal','green')),  -- null = picked from the id
  add column vet_permission text check (vet_permission in ('anytime','call_first','emergency_only')),  -- null = not said
  add column contacts       jsonb not null default '[]' check (jsonb_typeof(contacts) = 'array');  -- [{ "name", "relation", "phone" }]

alter table public.care_tasks
  add column amount         text not null default '',
  add column time_sensitive boolean not null default false,
  add column photo_paths    text[] not null default '{}',
  add check (deleted_at is null or (amount = '' and photo_paths = '{}'));

alter table public.task_occurrences
  add column answer     text not null default '',   -- a one-tap answer such as "Ate it all"
  add column photo_path text,
  add check (completed_by is not null or (answer = '' and photo_path is null));

-- What an owner asks of a sitter and lets them do, and what each person has seen.
alter table public.pet_relations
  add column starts_on             date,   -- a sitter's dates, as days in the pet's time zone,
  add column ends_on               date,   -- null = no end. Access stops after ends_on.
  add column can_edit_tasks        boolean not null default false,
  add column sees_home             boolean not null default true,
  add column notify_on_complete    boolean not null default true,
  add column photo_frequency       text not null default 'none' check (photo_frequency in ('none','daily','every_visit','lots')),
  add column check_in_out          boolean not null default false,
  add column notifications_seen_at timestamptz not null default now(),
  add check ((starts_on is null) = (ends_on is null)),
  add check (starts_on <= ends_on),
  add check (role = 'sitter' or ends_on is null);

-- How a caretaker gets in. Kept apart from pets because fewer people may read it.
create table public.home_access (
  pet_id        uuid primary key references public.pets on delete cascade,
  address       text not null default '',
  entry         text not null default '',
  code          text not null default '',
  wifi_name     text not null default '',
  wifi_password text not null default '',
  notes         text not null default ''
);

-- What a caretaker shares about a pet, and when they arrive and leave.
create table public.pet_updates (
  id          uuid primary key default gen_random_uuid(),
  pet_id      uuid not null references public.pets on delete cascade,
  posted_by   uuid not null references public.people,
  kind        text not null check (kind in ('post','arrived','left')),
  text        text not null default '',
  mood        text not null default '',
  photo_paths text[] not null default '{}',
  created_at  timestamptz not null default now(),
  check (kind <> 'post' or text <> '' or mood <> '' or photo_paths <> '{}')
);

create index on public.pet_updates (pet_id, created_at);


-- Access helpers ------------------------------------------------------------------------------

create function private.today(pet uuid) returns date
language sql stable security definer set search_path = '' as $$
  select (now() at time zone p.time_zone)::date from public.pets p where p.id = pet
$$;

-- As before, but a sitter's access stops once their dates are over.
create or replace function private.is_member(pet uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.pet_relations r
                 where r.pet_id = pet and r.person_id = private.me() and r.joined_at is not null
                   and (r.ends_on is null or r.ends_on >= private.today(pet)))
$$;

create function private.can_edit_tasks(pet uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select private.is_member(pet)
    and exists (select 1 from public.pet_relations r
                where r.pet_id = pet and r.person_id = private.me()
                  and (r.role = 'owner' or r.can_edit_tasks))
$$;

-- A sitter sees home details only if an owner lets them, and only during their dates.
create function private.can_see_home(pet uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select private.is_member(pet)
    and exists (select 1 from public.pet_relations r
                where r.pet_id = pet and r.person_id = private.me()
                  and (r.role = 'owner'
                       or (r.sees_home and (r.starts_on is null or r.starts_on <= private.today(pet)))))
$$;

-- As before, plus anyone who posted an update about your pets.
create or replace function private.can_see_person(who uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select who = private.me()
    or exists (select 1 from public.pet_relations r
               where who in (r.person_id, r.invited_by) and private.is_member(r.pet_id))
    or exists (select 1 from public.pet_relations r
               where r.person_id = private.me() and r.invited_by = who)
    or exists (select 1 from public.task_occurrences o
               join public.care_tasks t on t.id = o.task_id
               where who in (o.claimed_by, o.completed_by) and private.is_member(t.pet_id))
    or exists (select 1 from public.pet_updates u
               where u.posted_by = who and private.is_member(u.pet_id))
$$;

-- As before, plus "care/<pet id>/<file>": photos on tasks, completions and updates. The whole team
-- reads them and adds them, and owners can delete any of them. See the storage policies below.
create or replace function private.can_access_photo(path text, for_write boolean) returns boolean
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
      when private.photo_owner(path, 'care') is not null then
        case when for_write then private.is_owner(private.photo_owner(path, 'care'))
             else private.is_member(private.photo_owner(path, 'care')) end
    end, false)
$$;

create policy "team adds care photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and private.is_member(private.photo_owner(name, 'care')));
create policy "delete your own care photos" on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and private.photo_owner(name, 'care') is not null
         and owner_id = (select auth.uid())::text);


-- Write helpers -------------------------------------------------------------------------------

create function private.check_care_photos(pet uuid, paths text[]) returns void
language plpgsql stable set search_path = '' as $$
begin
  if exists (select 1 from unnest(paths) p where private.photo_owner(p, 'care') is distinct from pet) then
    raise exception 'invalid_photo_path';
  end if;
end $$;

create function private.check_contacts(contacts jsonb) returns void
language plpgsql immutable set search_path = '' as $$
begin
  if jsonb_typeof(contacts) is distinct from 'array' or exists (
       select 1 from jsonb_array_elements(contacts) c
       where jsonb_typeof(c) <> 'object' or jsonb_typeof(c -> 'name') is distinct from 'string'
          or jsonb_typeof(c -> 'relation') is distinct from 'string'
          or jsonb_typeof(c -> 'phone') is distinct from 'string') then
    raise exception 'invalid_contacts';
  end if;
end $$;

-- Sets a sitter's terms from {starts_on, ends_on, can_edit_tasks, sees_home, notify_on_complete,
-- photo_frequency, check_in_out}. Leaving the dates out clears them.
create function private.apply_terms(pet uuid, who uuid, terms jsonb) returns void
language sql set search_path = '' as $$
  update public.pet_relations r
    set starts_on          = (terms ->> 'starts_on')::date,
        ends_on            = (terms ->> 'ends_on')::date,
        can_edit_tasks     = coalesce((terms ->> 'can_edit_tasks')::boolean, r.can_edit_tasks),
        sees_home          = coalesce((terms ->> 'sees_home')::boolean, r.sees_home),
        notify_on_complete = coalesce((terms ->> 'notify_on_complete')::boolean, r.notify_on_complete),
        photo_frequency    = coalesce(terms ->> 'photo_frequency', r.photo_frequency),
        check_in_out       = coalesce((terms ->> 'check_in_out')::boolean, r.check_in_out)
    where r.pet_id = pet and r.person_id = who and r.role = 'sitter'
$$;


-- Reads ---------------------------------------------------------------------------------------

revoke all on public.home_access, public.pet_updates from anon, authenticated;
grant select on public.home_access, public.pet_updates to authenticated;

alter table public.home_access enable row level security;
alter table public.pet_updates enable row level security;

create policy "trusted members see home access" on public.home_access for select to authenticated
  using (private.can_see_home(pet_id));
create policy "members see updates" on public.pet_updates for select to authenticated
  using (private.is_member(pet_id));

-- Adds the pet's color and the sitter's dates. An invite whose dates are over is gone.
drop function public.my_invites();
create function public.my_invites()
returns table (pet_id uuid, pet_name text, species text, breed text, photo_path text, color text,
               role text, starts_on date, ends_on date,
               invited_by uuid, invited_by_name text, invited_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select p.id, p.name, p.species, p.breed, p.photo_path, p.color,
         r.role, r.starts_on, r.ends_on, r.invited_by, coalesce(i.name, ''), r.created_at
  from public.pet_relations r
  join public.pets p on p.id = r.pet_id
  left join public.people i on i.id = r.invited_by
  where r.person_id = private.me() and r.joined_at is null
    and (r.ends_on is null or r.ends_on >= private.today(p.id))
  order by r.created_at
$$;


-- Writes: pets --------------------------------------------------------------------------------

drop function public.create_pet(text, text, text, date, text, text, text[], text, jsonb, text, text, text, jsonb);
create function public.create_pet(
  name text, species text, breed text, born_on date, size text, time_zone text,
  must_not_eat text[], medical text, notes jsonb, vet_clinic text, vet_phone text,
  vet_address text, routine jsonb,
  color text default null, vet_permission text default null, contacts jsonb default '[]'
) returns uuid
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  pet uuid;
begin
  perform private.check_pet(name, time_zone, notes);
  perform private.check_contacts(contacts);
  if jsonb_typeof(routine) is distinct from 'array' then raise exception 'invalid_routine'; end if;
  if exists (select 1 from jsonb_to_recordset(routine) as t (title text)
             where coalesce(btrim(t.title), '') = '') then
    raise exception 'title_required';
  end if;
  insert into public.pets (name, species, breed, born_on, size, time_zone, must_not_eat, medical,
                           notes, vet_clinic, vet_phone, vet_address, color, vet_permission, contacts)
  values (btrim(name), species, btrim(breed), date_trunc('month', born_on)::date, size, time_zone,
          must_not_eat, medical, notes, vet_clinic, vet_phone, vet_address, color, vet_permission, contacts)
  returning id into pet;
  insert into public.pet_relations (pet_id, person_id, role, joined_at)
  values (pet, me, 'owner', now());
  insert into public.care_tasks (pet_id, kind, title, instructions, due_time, amount)
  select pet, t.kind, btrim(t.title), coalesce(t.instructions, ''),
         date_trunc('minute', t.due_time)::time, btrim(coalesce(t.amount, ''))
  from jsonb_to_recordset(routine)
       as t (kind text, title text, instructions text, due_time time, amount text);
  return pet;
end $$;

drop function public.update_pet(uuid, text, text, text, date, text, text, text, text[], text, jsonb, text, text, text);
create function public.update_pet(
  pet_id uuid, name text, species text, breed text, born_on date, size text, time_zone text,
  photo_path text, must_not_eat text[], medical text, notes jsonb, vet_clinic text,
  vet_phone text, vet_address text,
  color text default null, vet_permission text default null, contacts jsonb default null
) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
begin
  perform private.lock_pet_as_owner(pet_id);
  perform private.check_pet(name, time_zone, notes);
  if contacts is not null then perform private.check_contacts(contacts); end if;
  if photo_path is not null and private.photo_owner(photo_path, 'pets') is distinct from pet_id then
    raise exception 'invalid_photo_path';
  end if;
  update public.pets p
    set name = btrim(name), species = species, breed = btrim(breed),
        born_on = date_trunc('month', born_on)::date, size = size, time_zone = time_zone,
        photo_path = photo_path, must_not_eat = must_not_eat, medical = medical, notes = notes,
        vet_clinic = vet_clinic, vet_phone = vet_phone, vet_address = vet_address,
        color = coalesce(color, p.color), vet_permission = coalesce(vet_permission, p.vet_permission),
        contacts = coalesce(contacts, p.contacts)
    where p.id = pet_id;
end $$;

create function public.set_home_access(pet_id uuid, address text, entry text, code text,
                                       wifi_name text, wifi_password text, notes text) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
begin
  perform private.lock_pet_as_owner(pet_id);
  insert into public.home_access as h (pet_id, address, entry, code, wifi_name, wifi_password, notes)
  values (pet_id, btrim(address), btrim(entry), btrim(code), btrim(wifi_name), btrim(wifi_password), btrim(notes))
  on conflict on constraint home_access_pkey do update
    set address = excluded.address, entry = excluded.entry, code = excluded.code,
        wifi_name = excluded.wifi_name, wifi_password = excluded.wifi_password, notes = excluded.notes;
end $$;


-- Writes: care team ---------------------------------------------------------------------------

drop function public.invite(uuid, text, text, text);
create function public.invite(pet_id uuid, phone text, name text, role text,
                              terms jsonb default '{}') returns uuid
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
  perform private.apply_terms(pet_id, who, terms);
  return who;
end $$;

create function public.set_sitter_terms(pet_id uuid, person_id uuid, terms jsonb) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
begin
  perform private.lock_pet_as_owner(pet_id);
  perform private.apply_terms(pet_id, person_id, terms);
end $$;

-- As before, but an invite whose dates are over can't be accepted.
create or replace function public.accept_invite(pet_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
begin
  perform private.lock_pet(pet_id);
  update public.pet_relations r set joined_at = now(), notifications_seen_at = now()
    where r.pet_id = pet_id and r.person_id = me and r.joined_at is null
      and (r.ends_on is null or r.ends_on >= private.today(pet_id));
  if not found then raise exception 'no_invite'; end if;
end $$;

-- As before, and a sitter who becomes an owner no longer has dates.
create or replace function public.set_role(pet_id uuid, person_id uuid, role text) returns void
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
  update public.pet_relations r
    set role = role,
        starts_on = case when role = 'owner' then null else r.starts_on end,
        ends_on   = case when role = 'owner' then null else r.ends_on end
    where r.pet_id = pet_id and r.person_id = person_id;
end $$;


-- Writes: routine -----------------------------------------------------------------------------

-- Owners, and sitters an owner lets, change the routine.

drop function public.create_task(uuid, text, text, text, time);
create function public.create_task(pet_id uuid, kind text, title text, instructions text, due_time time,
                                   amount text default '', time_sensitive boolean default false,
                                   photo_paths text[] default '{}') returns uuid
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  task uuid;
begin
  perform private.lock_pet(pet_id);
  if not private.can_edit_tasks(pet_id) then raise exception 'not_an_owner'; end if;
  if coalesce(btrim(title), '') = '' then raise exception 'title_required'; end if;
  perform private.check_care_photos(pet_id, photo_paths);
  insert into public.care_tasks (pet_id, kind, title, instructions, due_time, amount, time_sensitive, photo_paths)
  values (pet_id, kind, btrim(title), instructions, date_trunc('minute', due_time)::time,
          btrim(amount), time_sensitive, photo_paths)
  returning id into task;
  return task;
end $$;

drop function public.update_task(uuid, text, text, text, time);
create function public.update_task(task_id uuid, kind text, title text, instructions text, due_time time,
                                   amount text default null, time_sensitive boolean default null,
                                   photo_paths text[] default null) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  t public.care_tasks := private.lock_live_task(task_id);
begin
  if not private.can_edit_tasks(t.pet_id) then raise exception 'not_an_owner'; end if;
  if coalesce(btrim(title), '') = '' then raise exception 'title_required'; end if;
  perform private.check_care_photos(t.pet_id, photo_paths);
  update public.care_tasks ct
    set kind = kind, title = btrim(title), instructions = instructions,
        due_time = date_trunc('minute', due_time)::time,
        amount = coalesce(btrim(amount), ct.amount),
        time_sensitive = coalesce(time_sensitive, ct.time_sensitive),
        photo_paths = coalesce(photo_paths, ct.photo_paths)
    where ct.id = task_id;
end $$;

create or replace function public.delete_task(task_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  t public.care_tasks := private.lock_live_task(task_id);
begin
  if not private.can_edit_tasks(t.pet_id) then raise exception 'not_an_owner'; end if;
  update public.care_tasks ct
    set title = '', instructions = '', amount = '', photo_paths = '{}', deleted_at = now()
    where ct.id = task_id;
  delete from public.task_occurrences o where o.task_id = task_id and o.completed_by is null;
end $$;


-- Writes: doing the work ----------------------------------------------------------------------

-- Replaces the note, answer and photo on a completion. Only the person who completed it can.
-- Older builds call set_completion_note, which leaves the answer and photo alone.
create function public.set_completion_details(task_id uuid, day date, note text, answer text, photo_path text)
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
  if photo_path is not null then perform private.check_care_photos(t.pet_id, array[photo_path]); end if;
  update public.task_occurrences x
    set note = btrim(coalesce(note, '')), answer = btrim(coalesce(answer, '')), photo_path = photo_path
    where x.task_id = task_id and x.day = day
    returning * into o;
  return o;
end $$;

create or replace function public.undo_completion(task_id uuid, day date) returns void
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
    update public.task_occurrences x
      set completed_by = null, completed_at = null, note = '', answer = '', photo_path = null
      where x.task_id = task_id and x.day = day;
  end if;
end $$;


-- Writes: updates and notifications -----------------------------------------------------------

create function public.post_update(pet_id uuid, kind text, text text default '', mood text default '',
                                   photo_paths text[] default '{}') returns uuid
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  update_id uuid;
begin
  perform private.lock_pet_as_member(pet_id);
  perform private.check_care_photos(pet_id, photo_paths);
  insert into public.pet_updates (pet_id, posted_by, kind, text, mood, photo_paths)
  values (pet_id, me, kind, btrim(text), mood, photo_paths)
  returning id into update_id;
  return update_id;
end $$;

-- The person who posted it or an owner can delete an update.
create function public.delete_update(update_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
begin
  delete from public.pet_updates u
    where u.id = update_id and private.is_member(u.pet_id)
      and (u.posted_by = me or private.is_owner(u.pet_id));
  if not found then raise exception 'not_allowed'; end if;
end $$;

create function public.mark_notifications_seen(pet_id uuid) returns void
language sql security definer set search_path = '' as $$
  update public.pet_relations r set notifications_seen_at = now()
    where r.pet_id = mark_notifications_seen.pet_id and r.person_id = private.me()
$$;


-- Changing your phone number ------------------------------------------------------------------

-- Supabase Auth texts a code to the new number and changes it once confirmed. The person's number
-- follows. Invites waiting on the new number move to them, since that is who they were meant for.
drop trigger refuse_phone_change on auth.users;
drop function private.refuse_phone_change();

create function private.change_phone() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  number text := '+' || ltrim(new.phone, '+');
  me uuid := (select a.person_id from private.accounts a where a.auth_user_id = new.id);
  invited uuid;
begin
  if me is null then return new; end if;
  select p.id into invited from public.people p where p.phone = number and p.id <> me;
  if invited is not null then
    if exists (select 1 from private.accounts a where a.person_id = invited) then
      raise exception 'phone_taken';
    end if;
    delete from public.pet_relations r
      where r.person_id = invited
        and (r.invited_by = me or exists (select 1 from public.pet_relations mine
                                          where mine.pet_id = r.pet_id and mine.person_id = me));
    update public.pet_relations r set person_id = me where r.person_id = invited;
    delete from public.people p where p.id = invited;
  end if;
  update public.people p set phone = number where p.id = me;
  return new;
end $$;

create trigger change_phone
  after update of phone on auth.users
  for each row when (old.phone_confirmed_at is not null and old.phone is distinct from new.phone)
  execute function private.change_phone();


-- Function access and live updates ------------------------------------------------------------

-- New functions start out callable by everyone, so this is set again.
revoke execute on all functions in schema public, private from public, anon, authenticated;
grant execute on all functions in schema public to authenticated;
grant execute on function private.me(), private.is_member(uuid), private.is_owner(uuid),
  private.is_invited(uuid), private.can_see_person(uuid), private.photo_owner(text, text),
  private.can_access_photo(text, boolean), private.can_see_home(uuid)
  to authenticated;

alter publication supabase_realtime
  add table public.people, public.home_access, public.pet_updates;
