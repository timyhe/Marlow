-- Smoke test for the core backend from 0002: sign-in, a pet, invites, claiming and completing, what a
-- stranger can see, and ownership rules. Later migrations have their own scripts here. Runs end to
-- end as real signed-in users, then rolls everything back, so it leaves no data behind and can be
-- run any number of times.
--
-- Run it from the repo:   supabase db query --remote -f supabase/tests/smoke.sql
-- Or paste it into the dashboard's SQL Editor.
-- Every row in the result should say passed = true.

begin;

-- Helpers -------------------------------------------------------------------------------------

create temp table results (n serial, label text, passed boolean, detail text);
grant all on results to authenticated, anon;
grant usage on sequence results_n_seq to authenticated, anon;

-- Acts as the signed-in auth user `uid` for the rest of the transaction, like a request from the app.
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

-- Runs `stmt` and passes when it fails with a message containing `expected`.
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

-- Ids shared between steps.
create function pg_temp.id(k text) returns uuid language sql as $$
  select nullif(current_setting('smoke.' || k, true), '')::uuid
$$;
create function pg_temp.set_id(k text, v uuid) returns void language sql as $$
  select set_config('smoke.' || k, v::text, true);
$$;

select pg_temp.set_id('owner',    '00000000-0000-4000-a000-00000000000a');
select pg_temp.set_id('sitter',   '00000000-0000-4000-a000-00000000000b');
select pg_temp.set_id('stranger', '00000000-0000-4000-a000-00000000000c');
select set_config('smoke.today', (now() at time zone 'America/New_York')::date::text, true);


-- Sign-in -------------------------------------------------------------------------------------

-- What Supabase Auth does when someone confirms their phone (it stores the number without "+").
insert into auth.users (id, instance_id, aud, role, phone, phone_confirmed_at)
values (pg_temp.id('owner'),    '00000000-0000-0000-0000-000000000000', 'authenticated',
        'authenticated', '15550100001', now()),
       (pg_temp.id('stranger'), '00000000-0000-0000-0000-000000000000', 'authenticated',
        'authenticated', '15550100003', now());

select pg_temp.ok('sign-in creates a person with the +number',
  exists (select 1 from private.accounts a join people p on p.id = a.person_id
          where a.auth_user_id = pg_temp.id('owner') and p.phone = '+15550100001'));


-- Owner creates a pet -------------------------------------------------------------------------

select pg_temp.as_user(pg_temp.id('owner'));

select public.update_profile('Brian', null);
select pg_temp.ok('update_profile sets my name',
  (select name from people where phone = '+15550100001') = 'Brian');

select pg_temp.set_id('pet', public.create_pet(
  'Marlow', 'dog', 'Shiba', '2022-03-15', 'medium', 'America/New_York', '{grapes}', '', '[]',
  '', '', '',
  '[{"kind":"food","title":"Breakfast","due_time":"08:00"},
    {"kind":"walk","title":"Evening walk","due_time":"18:00"}]'));

select pg_temp.ok('create_pet makes the pet, me as joined owner, and its routine',
  (select count(*) from pets) = 1
  and exists (select 1 from pet_relations where pet_id = pg_temp.id('pet') and role = 'owner'
              and joined_at is not null)
  and (select count(*) from care_tasks where pet_id = pg_temp.id('pet')) = 2);

select pg_temp.ok('born_on is stored as the first of the month',
  (select born_on from pets where id = pg_temp.id('pet')) = '2022-03-01');

select pg_temp.set_id('breakfast', (select id from care_tasks where title = 'Breakfast'));
select pg_temp.set_id('walk',      (select id from care_tasks where title = 'Evening walk'));

select pg_temp.fails('create_pet rejects a bad time zone',
  $$select public.create_pet('X','dog','','2022-01-01','small','Mars/Base','{}','','[]','','','','[]')$$,
  'invalid_time_zone');

select pg_temp.fails('the app cannot write tables directly',
  $$insert into pets (name, species, born_on, size, time_zone)
    values ('Sneaky','cat','2020-01-01','small','UTC')$$,
  'permission denied');


-- Inviting someone who has not signed up yet --------------------------------------------------

select pg_temp.set_id('sitter_person',
  public.invite(pg_temp.id('pet'), '+15550100002', 'Andrew', 'sitter'));

select pg_temp.fails('inviting the same number twice is refused',
  format($$select public.invite(%L, '+15550100002', 'Andrew', 'sitter')$$, pg_temp.id('pet')),
  'already_on_team');

select pg_temp.fails('a malformed phone is refused',
  format($$select public.invite(%L, '555-0100', 'X', 'sitter')$$, pg_temp.id('pet')),
  'invalid_phone');

select pg_temp.as_admin();
insert into auth.users (id, instance_id, aud, role, phone, phone_confirmed_at)
values (pg_temp.id('sitter'), '00000000-0000-0000-0000-000000000000', 'authenticated',
        'authenticated', '15550100002', now());

select pg_temp.ok('the invitee''s first sign-in links to the invited person',
  (select person_id from private.accounts where auth_user_id = pg_temp.id('sitter'))
    = pg_temp.id('sitter_person'));


-- The invitee before and after accepting ------------------------------------------------------

select pg_temp.as_user(pg_temp.id('sitter'));

select pg_temp.ok('before accepting: no pet visible, one invite in my_invites()',
  (select count(*) from pets) = 0
  and (select count(*) from public.my_invites()) = 1
  and (select pet_name || ' from ' || invited_by_name from public.my_invites()) = 'Marlow from Brian');

select public.accept_invite(pg_temp.id('pet'));

select pg_temp.ok('after accepting: the pet, its routine and the team are visible',
  (select count(*) from pets) = 1
  and (select count(*) from care_tasks) = 2
  and (select count(*) from pet_relations) = 2);

select pg_temp.fails('a sitter cannot edit the routine',
  format($$select public.create_task(%L, 'treat', 'Cookie', '', '15:00')$$, pg_temp.id('pet')),
  'not_an_owner');


-- Doing the work ------------------------------------------------------------------------------

select pg_temp.ok('sitter claims breakfast for today',
  (select claimed_by from public.claim(pg_temp.id('breakfast'), current_setting('smoke.today')::date))
    = pg_temp.id('sitter_person'));

select pg_temp.ok('sitter claims tomorrow''s walk ahead of time',
  (select claimed_by from public.claim(pg_temp.id('walk'), current_setting('smoke.today')::date + 1))
    is not null);

select pg_temp.as_user(pg_temp.id('owner'));

select pg_temp.fails('someone else''s claim cannot be taken',
  format($$select public.claim(%L, %L)$$, pg_temp.id('breakfast'), current_setting('smoke.today')),
  'already_claimed');

select pg_temp.ok('any member can complete, and the claim stays',
  (select completed_by is not null and claimed_by = pg_temp.id('sitter_person')
   from public.complete(pg_temp.id('breakfast'), current_setting('smoke.today')::date, 'Ate it all')));

select pg_temp.fails('completing a future day is refused',
  format($$select public.complete(%L, %L)$$, pg_temp.id('walk'),
         current_setting('smoke.today')::date + 1),
  'future_day');

select pg_temp.as_user(pg_temp.id('sitter'));

select pg_temp.fails('a sitter cannot undo someone else''s completion',
  format($$select public.undo_completion(%L, %L)$$, pg_temp.id('breakfast'),
         current_setting('smoke.today')),
  'not_allowed');


-- A stranger ----------------------------------------------------------------------------------

select pg_temp.as_user(pg_temp.id('stranger'));

select pg_temp.ok('a stranger sees no pets, tasks or other people',
  (select count(*) from pets) = 0 and (select count(*) from care_tasks) = 0
  and (select count(*) from people) = 1);

select pg_temp.fails('a stranger cannot claim a task',
  format($$select public.claim(%L, %L)$$, pg_temp.id('walk'), current_setting('smoke.today')),
  'not_a_member');

select pg_temp.as_admin();
select set_config('role', 'anon', true);
select pg_temp.fails('signed-out callers cannot call functions',
  format($$select public.claim(%L, %L)$$, pg_temp.id('walk'), current_setting('smoke.today')),
  'permission denied');


-- Ownership rules -----------------------------------------------------------------------------

select pg_temp.as_user(pg_temp.id('owner'));

select pg_temp.fails('the last owner cannot leave',
  format($$select public.remove_member(%L, %L)$$, pg_temp.id('pet'),
         (select id from people where phone = '+15550100001')),
  'last_owner');

select pg_temp.fails('the last owner cannot become a sitter',
  format($$select public.set_role(%L, %L, 'sitter')$$, pg_temp.id('pet'),
         (select id from people where phone = '+15550100001')),
  'last_owner');

select pg_temp.as_user(pg_temp.id('sitter'));
select public.remove_member(pg_temp.id('pet'), pg_temp.id('sitter_person'));

select pg_temp.as_admin();
select pg_temp.ok('leaving releases open claims but keeps completed work',
  not exists (select 1 from task_occurrences where task_id = pg_temp.id('walk'))
  and exists (select 1 from task_occurrences where task_id = pg_temp.id('breakfast')
              and completed_by is not null));

select pg_temp.as_user(pg_temp.id('owner'));
select public.delete_pet(pg_temp.id('pet'));

select pg_temp.as_admin();
select pg_temp.ok('delete_pet removes the pet, its team, routine and history',
  not exists (select 1 from pets where id = pg_temp.id('pet'))
  and not exists (select 1 from care_tasks where pet_id = pg_temp.id('pet'))
  and not exists (select 1 from pet_relations where pet_id = pg_temp.id('pet')));


-- Setup checks --------------------------------------------------------------------------------

select pg_temp.ok('the photos bucket exists and is private',
  exists (select 1 from storage.buckets where id = 'photos' and not public));

select pg_temp.ok('Realtime is on for the four tables',
  (select count(*) from pg_publication_tables
   where pubname = 'supabase_realtime' and schemaname = 'public'
     and tablename in ('pets','pet_relations','care_tasks','task_occurrences')) = 4);


-- Result --------------------------------------------------------------------------------------

select n, passed, label, detail from results order by n;

rollback;
