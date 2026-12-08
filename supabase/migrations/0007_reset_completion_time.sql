-- Keeps the time a task was first ticked off when someone changes it (0006), so they can put it back.
-- The app shows that time in "Time set manually" and calls reset_completion_time from there.


-- The ticked-off time, before the first change by hand -----------------------------------------

-- Null until someone changes the time. Counts only while completed_time_edited_at does (see 0006):
-- an old value left from before an undo is replaced on the next change.
alter table public.task_occurrences
  add column actual_completed_at timestamptz;


-- Changing the time --------------------------------------------------------------------------

-- As in 0006, and keeps the ticked-off time. A second change keeps the first one's original.
create or replace function public.set_completion_time(task_id uuid, day date, completed_at timestamptz)
returns public.task_occurrences
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  t public.care_tasks := private.lock_live_task(task_id);
  zone text := (select p.time_zone from public.pets p where p.id = t.pet_id);
  o public.task_occurrences;
  edited boolean;
begin
  select * into o from public.task_occurrences x where x.task_id = task_id and x.day = day;
  if not found or o.completed_by is null then raise exception 'not_completed'; end if;
  if o.completed_by <> me then raise exception 'not_allowed'; end if;
  if completed_at > now() then raise exception 'future_time'; end if;
  if (completed_at at time zone zone)::date <> day then raise exception 'wrong_day'; end if;
  edited := o.completed_time_edited_at is not null and o.completed_time_edited_at >= o.completed_at
            and o.actual_completed_at is not null;
  update public.task_occurrences x
    set completed_at = completed_at,
        completed_time_edited_at = now(),
        actual_completed_at = case when edited then o.actual_completed_at else o.completed_at end
    where x.task_id = task_id and x.day = day
    returning * into o;
  return o;
end $$;


-- Putting it back ----------------------------------------------------------------------------

-- Only the person who completed it can, and only while the time is changed by hand.
create function public.reset_completion_time(task_id uuid, day date)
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
  if o.completed_time_edited_at is null or o.completed_time_edited_at < o.completed_at
     or o.actual_completed_at is null then
    raise exception 'not_edited';
  end if;
  update public.task_occurrences x
    set completed_at = o.actual_completed_at, completed_time_edited_at = null, actual_completed_at = null
    where x.task_id = task_id and x.day = day
    returning * into o;
  return o;
end $$;


-- Undoing a completion clears the changed time too --------------------------------------------

-- As in 0005, plus clearing 0006's and this migration's columns when a claim keeps the row.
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
      set completed_by = null, completed_at = null, note = '', answer = '', photo_paths = '{}',
          completed_time_edited_at = null, actual_completed_at = null
      where x.task_id = task_id and x.day = day;
  end if;
end $$;


-- Function access: the same rules as 0003 ----------------------------------------------------

revoke execute on function public.reset_completion_time(uuid, date) from public, anon, authenticated;
grant execute on function public.reset_completion_time(uuid, date) to authenticated;
