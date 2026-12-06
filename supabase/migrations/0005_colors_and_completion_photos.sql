-- Matches the app's designs: ten avatar colors instead of six, and up to three photos on a
-- completion instead of one. Nothing had saved a completion photo yet, so photo_path is replaced.


-- Four more avatar colors: red, yellow, indigo and brown -------------------------------------

alter table public.pets drop constraint pets_color_check;
alter table public.pets add constraint pets_color_check
  check (color in ('orange','pink','purple','blue','teal','green','red','yellow','indigo','brown'));


-- Up to three photos on a completion ---------------------------------------------------------

-- Its check (no answer or photo without a completion) goes with it.
alter table public.task_occurrences drop column photo_path;

alter table public.task_occurrences
  add column photo_paths text[] not null default '{}' check (cardinality(photo_paths) <= 3),
  add check (completed_by is not null or (answer = '' and photo_paths = '{}'));

-- Replaces the note, answer and photos on a completion. Only the person who completed it can.
drop function public.set_completion_details(uuid, date, text, text, text);
create function public.set_completion_details(task_id uuid, day date, note text, answer text,
                                              photo_paths text[] default '{}')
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
  if cardinality(coalesce(photo_paths, '{}')) > 3 then raise exception 'too_many_photos'; end if;
  perform private.check_care_photos(t.pet_id, coalesce(photo_paths, '{}'));
  update public.task_occurrences x
    set note = btrim(coalesce(note, '')), answer = btrim(coalesce(answer, '')),
        photo_paths = coalesce(photo_paths, '{}')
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
      set completed_by = null, completed_at = null, note = '', answer = '', photo_paths = '{}'
      where x.task_id = task_id and x.day = day;
  end if;
end $$;


-- Function access: the same rules as 0003 ----------------------------------------------------

revoke execute on function public.set_completion_details(uuid, date, text, text, text[])
  from public, anon, authenticated;
grant execute on function public.set_completion_details(uuid, date, text, text, text[]) to authenticated;
