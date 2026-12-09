-- Checks for task schedules (0004). Runs as real signed-in users, then rolls everything back.
--
-- Run it from the repo:   supabase db query --remote -f supabase/tests/task_schedule.sql
-- Every row in the result should say passed = true.

begin;
-- To try a migration before pushing it, paste it here: it's rolled back with everything else.

create temp table results (n serial, label text, passed boolean, detail text);
grant all on results to authenticated, anon;
grant usage on sequence results_n_seq to authenticated, anon;

create function pg_temp.as_user(uid uuid) returns void language sql as $$
  select set_config('role', 'authenticated', true),
         set_config('request.jwt.claims',
                    json_build_object('sub', uid, 'role', 'authenticated')::text, true);
$$;

create function pg_temp.as_admin() returns void language sql as $$
  select set_config('role', 'none', true), set_config('request.jwt.claims', '', true);
$$;

create function pg_temp.ok(label text, cond boolean, detail text default null) returns void
language sql as $$
  insert into pg_temp.results (label, passed, detail) values (label, coalesce(cond, false), detail);
$$;

create function pg_temp.fails(label text, stmt text, expected text) returns void
language plpgsql as $$
declare
  msg text := '(no error)';
begin
  begin
    execute stmt;
  exception when others then
    msg := sqlerrm;
  end;
  insert into pg_temp.results (label, passed, detail) values (label, position(expected in msg) > 0, msg);
end $$;

create function pg_temp.id(k text) returns uuid language sql as $$
  select nullif(current_setting('sched.' || k, true), '')::uuid
$$;
create function pg_temp.set_id(k text, v uuid) returns void language sql as $$
  select set_config('sched.' || k, v::text, true);
$$;
create function pg_temp.today() returns date language sql as $$
  select (now() at time zone 'America/New_York')::date
$$;
create function pg_temp.task(t text) returns public.care_tasks language sql as $$
  select * from public.care_tasks where id = pg_temp.id(t)
$$;

select pg_temp.set_id('owner', '00000000-0000-4000-a000-0000000000a1');
insert into auth.users (id, instance_id, aud, role, phone, phone_confirmed_at)
values (pg_temp.id('owner'), '00000000-0000-0000-0000-000000000000', 'authenticated',
        'authenticated', '15550100091', now());


-- Creating ------------------------------------------------------------------------------------

select pg_temp.as_user(pg_temp.id('owner'));

-- A pet whose routine carries schedules, the way the app's create_pet sends them.
select pg_temp.set_id('pet', public.create_pet(
  'Marlow', 'dog', 'Shiba', '2022-03-15', 'medium', 'America/New_York', '{}', '', '[]', '', '', '',
  jsonb_build_array(
    jsonb_build_object('kind', 'food', 'title', 'Breakfast', 'due_time', '08:00'),
    jsonb_build_object('kind', 'medication', 'title', 'Pill', 'due_time', '09:00',
                       'time_sensitive', true, 'repeats', 'weekly',
                       'weekday', extract(isodow from pg_temp.today())::int),
    jsonb_build_object('kind', 'grooming', 'title', 'Bath', 'due_time', '10:00',
                       'repeats', 'once', 'once_on', pg_temp.today()))));

select pg_temp.ok('create_pet keeps the routine''s schedules',
  (select repeats = 'daily' and not time_sensitive from care_tasks where title = 'Breakfast')
  and (select repeats = 'weekly' and weekday = extract(isodow from pg_temp.today()) and time_sensitive
       from care_tasks where title = 'Pill')
  and (select repeats = 'once' and once_on = pg_temp.today() from care_tasks where title = 'Bath'));

select pg_temp.fails('create_pet rejects a weekly item without a weekday',
  $$select public.create_pet('X','dog','','2022-01-01','small','UTC','{}','','[]','','','',
    '[{"kind":"food","title":"A","due_time":"08:00","repeats":"weekly"}]')$$,
  'invalid_weekday');

-- An older build's create_task call: no schedule, so a daily task.
select pg_temp.set_id('daily', public.create_task(pg_temp.id('pet'), 'walk', 'Walk', '', '07:00'));
select pg_temp.ok('create_task without a schedule makes a daily task',
  (pg_temp.task('daily')).repeats = 'daily' and (pg_temp.task('daily')).weekday is null);

-- 0003's parameters still work alongside the schedule.
select pg_temp.set_id('other_day', public.create_task(pg_temp.id('pet'), 'play', 'Fetch', '', '12:00',
  amount => '20 min', time_sensitive => true, repeats => 'weekly',
  weekday => (extract(isodow from pg_temp.today())::int % 7 + 1)::smallint));
select pg_temp.ok('create_task stores amount, time sensitive and a weekly schedule',
  (pg_temp.task('other_day')).amount = '20 min' and (pg_temp.task('other_day')).time_sensitive
  and (pg_temp.task('other_day')).weekday = extract(isodow from pg_temp.today())::int % 7 + 1);

select pg_temp.set_id('tomorrow', public.create_task(pg_temp.id('pet'), 'treat', 'Treat', '', '15:00',
  repeats => 'once', once_on => pg_temp.today() + 1));

select pg_temp.fails('create_task rejects an unknown repeats',
  $$select public.create_task(pg_temp.id('pet'), 'food', 'X', '', '08:00', repeats => 'monthly')$$,
  'invalid_repeats');
select pg_temp.fails('create_task rejects weekly without a weekday',
  $$select public.create_task(pg_temp.id('pet'), 'food', 'X', '', '08:00', repeats => 'weekly')$$,
  'invalid_weekday');
select pg_temp.fails('create_task rejects a weekday out of range',
  $$select public.create_task(pg_temp.id('pet'), 'food', 'X', '', '08:00', repeats => 'weekly',
    weekday => 8::smallint)$$,
  'invalid_weekday');
select pg_temp.fails('create_task rejects once without a date',
  $$select public.create_task(pg_temp.id('pet'), 'food', 'X', '', '08:00', repeats => 'once')$$,
  'invalid_once_on');
select pg_temp.fails('create_task rejects a weekday on a daily task',
  $$select public.create_task(pg_temp.id('pet'), 'food', 'X', '', '08:00', weekday => 3::smallint)$$,
  'invalid_weekday');


-- Doing the work ------------------------------------------------------------------------------

select public.claim(pg_temp.id('daily'), pg_temp.today());
select pg_temp.ok('a daily task can be claimed today',
  exists (select 1 from task_occurrences where task_id = pg_temp.id('daily') and day = pg_temp.today()));

select public.complete((select id from care_tasks where title = 'Pill'), pg_temp.today());
select public.complete((select id from care_tasks where title = 'Bath'), pg_temp.today());
select pg_temp.ok('weekly and one-time tasks complete on their day',
  (select count(*) from task_occurrences o join care_tasks t on t.id = o.task_id
   where t.title in ('Pill', 'Bath') and o.completed_by is not null) = 2);

select pg_temp.fails('a weekly task can''t be completed on another weekday',
  $$select public.complete(pg_temp.id('other_day'), pg_temp.today())$$, 'not_scheduled');
select pg_temp.fails('a weekly task can''t be claimed on another weekday',
  $$select public.claim(pg_temp.id('other_day'), pg_temp.today())$$, 'not_scheduled');
select pg_temp.fails('a one-time task can''t be claimed before its day',
  $$select public.claim(pg_temp.id('tomorrow'), pg_temp.today())$$, 'not_scheduled');

select public.undo_completion((select id from care_tasks where title = 'Bath'), pg_temp.today());
select pg_temp.ok('undo still works',
  not exists (select 1 from task_occurrences o join care_tasks t on t.id = o.task_id
              where t.title = 'Bath' and o.completed_by is not null));


-- Editing -------------------------------------------------------------------------------------

-- An older build's update_task call leaves the schedule and 0003's fields alone.
select public.update_task(pg_temp.id('other_day'), 'play', 'Fetch!', '', '12:30');
select pg_temp.ok('update_task without a schedule keeps it, and keeps the amount',
  (pg_temp.task('other_day')).repeats = 'weekly' and (pg_temp.task('other_day')).weekday is not null
  and (pg_temp.task('other_day')).amount = '20 min' and (pg_temp.task('other_day')).time_sensitive
  and (pg_temp.task('other_day')).title = 'Fetch!');

select public.update_task(pg_temp.id('other_day'), 'play', 'Fetch!', '', '12:30',
  amount => '30 min', time_sensitive => false, repeats => 'daily');
select pg_temp.ok('update_task with repeats replaces the schedule and sets the other fields',
  (pg_temp.task('other_day')).repeats = 'daily' and (pg_temp.task('other_day')).weekday is null
  and (pg_temp.task('other_day')).amount = '30 min' and not (pg_temp.task('other_day')).time_sensitive);

select public.update_task(pg_temp.id('daily'), 'walk', 'Walk', '', '07:00', repeats => 'once',
  once_on => pg_temp.today() + 3);
select pg_temp.ok('update_task can make a task one-time',
  (pg_temp.task('daily')).repeats = 'once' and (pg_temp.task('daily')).once_on = pg_temp.today() + 3);

select pg_temp.fails('update_task rejects a bad schedule',
  $$select public.update_task(pg_temp.id('daily'), 'walk', 'Walk', '', '07:00', repeats => 'weekly')$$,
  'invalid_weekday');

select public.release(pg_temp.id('daily'), pg_temp.today());
select pg_temp.ok('release works on a day the task no longer happens',
  not exists (select 1 from task_occurrences where task_id = pg_temp.id('daily') and day = pg_temp.today()));

select public.delete_task(pg_temp.id('tomorrow'));
select pg_temp.ok('delete_task still works',
  (pg_temp.task('tomorrow')).deleted_at is not null);


-- Access --------------------------------------------------------------------------------------

select pg_temp.as_admin();

select pg_temp.ok('one create_task and one update_task, both for signed-in people only',
  (select count(*) from pg_proc where proname = 'create_task' and pronamespace = 'public'::regnamespace) = 1
  and (select count(*) from pg_proc where proname = 'update_task' and pronamespace = 'public'::regnamespace) = 1
  and has_function_privilege('authenticated',
        'public.create_task(uuid, text, text, text, time, text, boolean, text[], text, smallint, date)', 'execute')
  and not has_function_privilege('anon',
        'public.create_task(uuid, text, text, text, time, text, boolean, text[], text, smallint, date)', 'execute')
  and has_function_privilege('authenticated',
        'public.update_task(uuid, text, text, text, time, text, boolean, text[], text, smallint, date)', 'execute')
  and has_function_privilege('authenticated',
        'public.create_pet(text, text, text, date, text, text, text[], text, jsonb, text, text, text, jsonb, text, text, jsonb)', 'execute'));

select pg_temp.ok('nobody but the definer functions can call the private schedule helpers',
  not has_function_privilege('authenticated', 'private.check_schedule(text, smallint, date)', 'execute')
  and not has_function_privilege('authenticated', 'private.is_scheduled(public.care_tasks, date)', 'execute')
  and not has_function_privilege('authenticated', 'private.check_day(public.care_tasks, date, boolean)', 'execute'));


-- Result --------------------------------------------------------------------------------------

select n, passed, label, detail from results order by n;

rollback;
