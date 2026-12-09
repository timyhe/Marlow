-- Checks for changing a completion's done time (0006) and putting it back (0007). Runs as real
-- signed-in users, then rolls everything back.
--
-- Run it from the repo:   supabase db query --remote -f supabase/tests/completion_time.sql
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
  select nullif(current_setting('ctime.' || k, true), '')::uuid
$$;
create function pg_temp.set_id(k text, v uuid) returns void language sql as $$
  select set_config('ctime.' || k, v::text, true);
$$;
create function pg_temp.today() returns date language sql as $$
  select (now() at time zone 'America/New_York')::date
$$;
-- A moment earlier today in the pet's time zone: halfway between midnight and now.
create function pg_temp.earlier(fraction float default 0.5) returns timestamptz language sql as $$
  select (pg_temp.today()::timestamp at time zone 'America/New_York')
         + (now() - (pg_temp.today()::timestamp at time zone 'America/New_York')) * fraction
$$;
create function pg_temp.occ() returns public.task_occurrences language sql as $$
  select * from public.task_occurrences where task_id = pg_temp.id('task') and day = pg_temp.today()
$$;

select pg_temp.set_id('owner',  '00000000-0000-4000-a000-0000000000c1');
select pg_temp.set_id('sitter', '00000000-0000-4000-a000-0000000000c2');
insert into auth.users (id, instance_id, aud, role, phone, phone_confirmed_at)
values (pg_temp.id('owner'), '00000000-0000-0000-0000-000000000000', 'authenticated',
        'authenticated', '15550100081', now());


-- A pet, a sitter and a completed task --------------------------------------------------------

select pg_temp.as_user(pg_temp.id('owner'));
select public.update_profile('Owner', null);
select pg_temp.set_id('pet', public.create_pet(
  'Marlow', 'dog', '', '2022-03-15', 'medium', 'America/New_York', '{}', '', '[]', '', '', '', '[]'));
select pg_temp.set_id('task', public.create_task(pg_temp.id('pet'), 'food', 'Breakfast', '', '08:00'));
select public.invite(pg_temp.id('pet'), '+15550100082', 'Sitter', 'sitter');

select pg_temp.as_admin();
insert into auth.users (id, instance_id, aud, role, phone, phone_confirmed_at)
values (pg_temp.id('sitter'), '00000000-0000-0000-0000-000000000000', 'authenticated',
        'authenticated', '15550100082', now());
select pg_temp.as_user(pg_temp.id('sitter'));
select public.accept_invite(pg_temp.id('pet'));

select pg_temp.as_user(pg_temp.id('owner'));
-- Claimed first, so undoing the completion keeps the row and its claim.
select public.claim(pg_temp.id('task'), pg_temp.today());
select public.complete(pg_temp.id('task'), pg_temp.today());
create temp table ticked as select (pg_temp.occ()).completed_at as at;
grant all on ticked to authenticated;


-- Changing the time ---------------------------------------------------------------------------

select pg_temp.fails('reset is refused before the time was changed',
  format($$select public.reset_completion_time(%L, %L)$$, pg_temp.id('task'), pg_temp.today()),
  'not_edited');

select public.set_completion_time(pg_temp.id('task'), pg_temp.today(), pg_temp.earlier(0.5));
select pg_temp.ok('set_completion_time moves the time and keeps the ticked-off one',
  (pg_temp.occ()).completed_at = pg_temp.earlier(0.5)
  and (pg_temp.occ()).completed_time_edited_at is not null
  and (pg_temp.occ()).actual_completed_at = (select at from ticked));

select public.set_completion_time(pg_temp.id('task'), pg_temp.today(), pg_temp.earlier(0.25));
select pg_temp.ok('a second change keeps the first ticked-off time',
  (pg_temp.occ()).completed_at = pg_temp.earlier(0.25)
  and (pg_temp.occ()).actual_completed_at = (select at from ticked));

select pg_temp.fails('a time in the future is refused',
  format($$select public.set_completion_time(%L, %L, now() + interval '1 hour')$$,
         pg_temp.id('task'), pg_temp.today()),
  'future_time');
select pg_temp.fails('a time on another day is refused',
  format($$select public.set_completion_time(%L, %L, %L)$$,
         pg_temp.id('task'), pg_temp.today(), pg_temp.earlier(0.5) - interval '1 day'),
  'wrong_day');


-- Only the person who completed it ------------------------------------------------------------

select pg_temp.as_user(pg_temp.id('sitter'));
select pg_temp.fails('someone else cannot change the time',
  format($$select public.set_completion_time(%L, %L, %L)$$,
         pg_temp.id('task'), pg_temp.today(), pg_temp.earlier(0.5)),
  'not_allowed');
select pg_temp.fails('someone else cannot reset it',
  format($$select public.reset_completion_time(%L, %L)$$, pg_temp.id('task'), pg_temp.today()),
  'not_allowed');
select pg_temp.ok('the team sees the changed time and the original',
  (pg_temp.occ()).actual_completed_at = (select at from ticked));


-- Putting it back -----------------------------------------------------------------------------

select pg_temp.as_user(pg_temp.id('owner'));
select public.reset_completion_time(pg_temp.id('task'), pg_temp.today());
select pg_temp.ok('reset puts back the ticked-off time and clears the edit',
  (pg_temp.occ()).completed_at = (select at from ticked)
  and (pg_temp.occ()).completed_time_edited_at is null
  and (pg_temp.occ()).actual_completed_at is null);


-- Undo clears it ------------------------------------------------------------------------------

select public.set_completion_time(pg_temp.id('task'), pg_temp.today(), pg_temp.earlier(0.5));
select public.undo_completion(pg_temp.id('task'), pg_temp.today());
select pg_temp.ok('undo with a claim kept clears the changed time',
  (pg_temp.occ()).completed_at is null
  and (pg_temp.occ()).completed_time_edited_at is null
  and (pg_temp.occ()).actual_completed_at is null);
select pg_temp.fails('reset is refused once the completion is undone',
  format($$select public.reset_completion_time(%L, %L)$$, pg_temp.id('task'), pg_temp.today()),
  'not_completed');


-- Access --------------------------------------------------------------------------------------

select pg_temp.as_admin();
select pg_temp.ok('both functions are for signed-in people only',
  has_function_privilege('authenticated', 'public.set_completion_time(uuid, date, timestamptz)', 'execute')
  and not has_function_privilege('anon', 'public.set_completion_time(uuid, date, timestamptz)', 'execute')
  and has_function_privilege('authenticated', 'public.reset_completion_time(uuid, date)', 'execute')
  and not has_function_privilege('anon', 'public.reset_completion_time(uuid, date)', 'execute'));


-- Result --------------------------------------------------------------------------------------

select n, passed, label, detail from results order by n;

rollback;
