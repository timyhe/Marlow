-- Checks for the ten pet colors and up to three photos on a completion (0005). Runs as real
-- signed-in users, then rolls everything back.
--
-- Run it from the repo:   supabase db query --remote -f supabase/tests/colors_and_completion_photos.sql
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

select pg_temp.set_id('owner', '00000000-0000-4000-a000-0000000000b1');
insert into auth.users (id, instance_id, aud, role, phone, phone_confirmed_at)
values (pg_temp.id('owner'), '00000000-0000-0000-0000-000000000000', 'authenticated',
        'authenticated', '15550100092', now());


-- Colors -------------------------------------------------------------------------------------

select pg_temp.as_user(pg_temp.id('owner'));

select pg_temp.set_id('pet', public.create_pet(
  'Marlow', 'dog', 'Shiba', '2022-03-15', 'medium', 'America/New_York', '{}', '', '[]', '', '', '',
  '[{"kind":"food","title":"Breakfast","due_time":"08:00"}]', color => 'brown'));
select pg_temp.ok('a pet can be one of the new colors',
  (select color from pets where id = pg_temp.id('pet')) = 'brown');

select pg_temp.fails('an unknown color is refused',
  $$select public.create_pet('X','dog','','2022-01-01','small','UTC','{}','','[]','','','','[]', color => 'mauve')$$,
  'pets_color_check');


-- Completion photos ---------------------------------------------------------------------------

select pg_temp.set_id('task', (select id from care_tasks where pet_id = pg_temp.id('pet')));
select public.complete(pg_temp.id('task'), pg_temp.today());

select public.set_completion_details(pg_temp.id('task'), pg_temp.today(), 'Good boy', 'Ate it all',
  array['care/' || pg_temp.id('pet') || '/a.jpg', 'care/' || pg_temp.id('pet') || '/b.jpg',
        'care/' || pg_temp.id('pet') || '/c.jpg']);
select pg_temp.ok('a completion keeps a note, an answer and three photos',
  (select note = 'Good boy' and answer = 'Ate it all' and cardinality(photo_paths) = 3
   from task_occurrences where task_id = pg_temp.id('task') and day = pg_temp.today()));

select pg_temp.fails('a fourth photo is refused',
  $$select public.set_completion_details(pg_temp.id('task'), pg_temp.today(), '', '',
    array['care/' || pg_temp.id('pet') || '/a.jpg', 'care/' || pg_temp.id('pet') || '/b.jpg',
          'care/' || pg_temp.id('pet') || '/c.jpg', 'care/' || pg_temp.id('pet') || '/d.jpg'])$$,
  'too_many_photos');

select pg_temp.fails('a photo from another pet''s folder is refused',
  $$select public.set_completion_details(pg_temp.id('task'), pg_temp.today(), '', '',
    array['care/00000000-0000-4000-a000-000000000000/a.jpg'])$$,
  'invalid_photo_path');

select public.set_completion_details(pg_temp.id('task'), pg_temp.today(), 'Just the note', '');
select pg_temp.ok('leaving the photos out clears them',
  (select photo_paths = '{}' and note = 'Just the note'
   from task_occurrences where task_id = pg_temp.id('task') and day = pg_temp.today()));

select public.set_completion_details(pg_temp.id('task'), pg_temp.today(), '', 'Ate some',
  array['care/' || pg_temp.id('pet') || '/a.jpg']);
select public.undo_completion(pg_temp.id('task'), pg_temp.today());
select pg_temp.ok('undo removes the completion with its photos',
  not exists (select 1 from task_occurrences where task_id = pg_temp.id('task') and day = pg_temp.today()));


-- Access --------------------------------------------------------------------------------------

select pg_temp.as_admin();

select pg_temp.ok('one set_completion_details, for signed-in people only',
  (select count(*) from pg_proc where proname = 'set_completion_details' and pronamespace = 'public'::regnamespace) = 1
  and has_function_privilege('authenticated', 'public.set_completion_details(uuid, date, text, text, text[])', 'execute')
  and not has_function_privilege('anon', 'public.set_completion_details(uuid, date, text, text, text[])', 'execute'));


-- Result --------------------------------------------------------------------------------------

select n, passed, label, detail from results order by n;

rollback;
