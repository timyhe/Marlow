-- Lets whoever completed a task change its "done at" time, for when it was logged late, and records
-- that it was changed so owners can see it.


-- When the done-at time was last changed by hand ---------------------------------------------

-- Null until someone changes the time. Read as edited only while it's at or after completed_at:
-- completing again after an undo sets completed_at to now, which is later, so an old edit stops counting
-- without the other functions having to clear it.
alter table public.task_occurrences
  add column completed_time_edited_at timestamptz;


-- Changing the time --------------------------------------------------------------------------

-- Only the person who completed it can. The new time must be on the occurrence's day (in the pet's
-- time zone) and not in the future.
create function public.set_completion_time(task_id uuid, day date, completed_at timestamptz)
returns public.task_occurrences
language plpgsql security definer set search_path = '' as $$
#variable_conflict use_variable
declare
  me uuid := private.require_me();
  t public.care_tasks := private.lock_live_task(task_id);
  zone text := (select p.time_zone from public.pets p where p.id = t.pet_id);
  o public.task_occurrences;
begin
  select * into o from public.task_occurrences x where x.task_id = task_id and x.day = day;
  if not found or o.completed_by is null then raise exception 'not_completed'; end if;
  if o.completed_by <> me then raise exception 'not_allowed'; end if;
  if completed_at > now() then raise exception 'future_time'; end if;
  if (completed_at at time zone zone)::date <> day then raise exception 'wrong_day'; end if;
  update public.task_occurrences x
    set completed_at = completed_at, completed_time_edited_at = now()
    where x.task_id = task_id and x.day = day
    returning * into o;
  return o;
end $$;


-- Function access: the same rules as 0003 ----------------------------------------------------

revoke execute on function public.set_completion_time(uuid, date, timestamptz) from public, anon, authenticated;
grant execute on function public.set_completion_time(uuid, date, timestamptz) to authenticated;
