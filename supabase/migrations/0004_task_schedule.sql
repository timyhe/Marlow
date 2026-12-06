-- How often a task happens: every day, one day a week, or once. Before this every task was daily,
-- which the default keeps. (Time sensitive came in 0003.)

alter table public.care_tasks
  add column repeats        text    not null default 'daily' check (repeats in ('daily','weekly','once')),
  add column weekday        smallint check (weekday between 1 and 7),  -- weekly: ISO day, 1 = Monday
  add column once_on        date,                                      -- once: the day, in the pet's timezone
  add check ((repeats = 'weekly') = (weekday is not null)),
  add check ((repeats = 'once') = (once_on is not null));

-- Whether a task happens on a day in the pet's timezone, by its schedule alone.
create function private.is_scheduled(t public.care_tasks, day date) returns boolean
language sql immutable set search_path = '' as $$
  select case t.repeats
    when 'weekly' then extract(isodow from day) = t.weekday
    when 'once' then day = t.once_on
    else true
  end
$$;

-- As before, plus: a new claim or completion is only for a day the task happens on.
create or replace function private.check_day(t public.care_tasks, day date, completing boolean) returns void
language plpgsql stable set search_path = '' as $$
declare
  zone text := (select p.time_zone from public.pets p where p.id = t.pet_id);
begin
  if day < (t.created_at at time zone zone)::date then raise exception 'before_task_created'; end if;
  if completing and day > (now() at time zone zone)::date then raise exception 'future_day'; end if;
  if not private.is_scheduled(t, day) then raise exception 'not_scheduled'; end if;
end $$;

-- Raises unless the schedule fields fit together. The table checks say the same; this gives a
-- short code instead of a constraint name.
create function private.check_schedule(repeats text, weekday smallint, once_on date) returns void
language plpgsql immutable set search_path = '' as $$
begin
  if repeats is null or repeats not in ('daily', 'weekly', 'once') then raise exception 'invalid_repeats'; end if;
  if (repeats = 'weekly') <> (weekday is not null) or weekday not between 1 and 7 then
    raise exception 'invalid_weekday';
  end if;
  if (repeats = 'once') <> (once_on is not null) then raise exception 'invalid_once_on'; end if;
end $$;


-- Writes: routine, with the schedule --------------------------------------------------------

-- 0003's create_task, plus the schedule. The new fields have defaults, so builds that don't send
-- them still create daily tasks.
drop function public.create_task(uuid, text, text, text, time, text, boolean, text[]);
create function public.create_task(pet_id uuid, kind text, title text, instructions text, due_time time,
                                   amount text default '', time_sensitive boolean default false,
                                   photo_paths text[] default '{}', repeats text default 'daily',
                                   weekday smallint default null, once_on date default null) returns uuid
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  task uuid;
begin
  perform private.lock_pet(pet_id);
  if not private.can_edit_tasks(pet_id) then raise exception 'not_an_owner'; end if;
  if coalesce(btrim(title), '') = '' then raise exception 'title_required'; end if;
  perform private.check_care_photos(pet_id, photo_paths);
  perform private.check_schedule(repeats, weekday, once_on);
  insert into public.care_tasks (pet_id, kind, title, instructions, due_time, amount, time_sensitive,
                                 photo_paths, repeats, weekday, once_on)
  values (pet_id, kind, btrim(title), instructions, date_trunc('minute', due_time)::time,
          btrim(coalesce(amount, '')), coalesce(time_sensitive, false), coalesce(photo_paths, '{}'),
          repeats, weekday, once_on)
  returning id into task;
  return task;
end $$;

-- 0003's update_task, plus the schedule. A field left out (null) keeps its value, so builds that
-- don't send them change nothing. `repeats` given replaces the whole schedule: `weekday` and
-- `once_on` are taken as sent.
drop function public.update_task(uuid, text, text, text, time, text, boolean, text[]);
create function public.update_task(task_id uuid, kind text, title text, instructions text, due_time time,
                                   amount text default null, time_sensitive boolean default null,
                                   photo_paths text[] default null, repeats text default null,
                                   weekday smallint default null, once_on date default null) returns void
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  t public.care_tasks := private.lock_live_task(task_id);
begin
  if not private.can_edit_tasks(t.pet_id) then raise exception 'not_an_owner'; end if;
  if coalesce(btrim(title), '') = '' then raise exception 'title_required'; end if;
  perform private.check_care_photos(t.pet_id, photo_paths);
  if repeats is not null then perform private.check_schedule(repeats, weekday, once_on); end if;
  update public.care_tasks ct
    set kind = kind, title = btrim(title), instructions = instructions,
        due_time = date_trunc('minute', due_time)::time,
        amount = coalesce(btrim(amount), ct.amount),
        time_sensitive = coalesce(time_sensitive, ct.time_sensitive),
        photo_paths = coalesce(photo_paths, ct.photo_paths),
        repeats = coalesce(repeats, ct.repeats),
        weekday = case when repeats is null then ct.weekday else weekday end,
        once_on = case when repeats is null then ct.once_on else once_on end
    where ct.id = task_id;
end $$;

-- 0003's create_pet. `routine` items may now also carry time_sensitive, repeats, weekday and
-- once_on; left out, a task is daily and not time sensitive.
create or replace function public.create_pet(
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
  item record;
begin
  perform private.check_pet(name, time_zone, notes);
  perform private.check_contacts(contacts);
  if jsonb_typeof(routine) is distinct from 'array' then raise exception 'invalid_routine'; end if;
  if exists (select 1 from jsonb_to_recordset(routine) as t (title text)
             where coalesce(btrim(t.title), '') = '') then
    raise exception 'title_required';
  end if;
  for item in select coalesce(t.repeats, 'daily') as repeats, t.weekday, t.once_on
              from jsonb_to_recordset(routine) as t (repeats text, weekday smallint, once_on date) loop
    perform private.check_schedule(item.repeats, item.weekday, item.once_on);
  end loop;
  insert into public.pets (name, species, breed, born_on, size, time_zone, must_not_eat, medical,
                           notes, vet_clinic, vet_phone, vet_address, color, vet_permission, contacts)
  values (btrim(name), species, btrim(breed), date_trunc('month', born_on)::date, size, time_zone,
          must_not_eat, medical, notes, vet_clinic, vet_phone, vet_address, color, vet_permission, contacts)
  returning id into pet;
  insert into public.pet_relations (pet_id, person_id, role, joined_at)
  values (pet, me, 'owner', now());
  insert into public.care_tasks (pet_id, kind, title, instructions, due_time, amount, time_sensitive,
                                 repeats, weekday, once_on)
  select pet, t.kind, btrim(t.title), coalesce(t.instructions, ''),
         date_trunc('minute', t.due_time)::time, btrim(coalesce(t.amount, '')),
         coalesce(t.time_sensitive, false), coalesce(t.repeats, 'daily'), t.weekday, t.once_on
  from jsonb_to_recordset(routine)
       as t (kind text, title text, instructions text, due_time time, amount text,
             time_sensitive boolean, repeats text, weekday smallint, once_on date);
  return pet;
end $$;


-- Function access: the same rules as 0003 ----------------------------------------------------

-- New functions start out callable by everyone. The private helpers here are only called from
-- security definer functions, so nobody else needs them.
revoke execute on function private.is_scheduled(public.care_tasks, date),
  private.check_day(public.care_tasks, date, boolean), private.check_schedule(text, smallint, date),
  public.create_task(uuid, text, text, text, time, text, boolean, text[], text, smallint, date),
  public.update_task(uuid, text, text, text, time, text, boolean, text[], text, smallint, date),
  public.create_pet(text, text, text, date, text, text, text[], text, jsonb, text, text, text, jsonb, text, text, jsonb)
  from public, anon, authenticated;
grant execute on function
  public.create_task(uuid, text, text, text, time, text, boolean, text[], text, smallint, date),
  public.update_task(uuid, text, text, text, time, text, boolean, text[], text, smallint, date),
  public.create_pet(text, text, text, date, text, text, text[], text, jsonb, text, text, text, jsonb, text, text, jsonb)
  to authenticated;
