create table people (
  id         uuid primary key default gen_random_uuid(),
  phone      text unique,              -- E.164. The identifier people sign in and are invited with.
  name       text not null default '', -- empty until the person, or whoever invites them, gives one
  photo_path text,
  created_at timestamptz not null default now(),
  deleted_at timestamptz,              -- set when the account is deleted; see Deletion
  check (phone ~ '^\+[1-9][0-9]{7,14}$'),
  check ((deleted_at is null) = (phone is not null)),   -- a live person always has a phone; a deleted one never does
  check (deleted_at is null or (name = '' and photo_path is null))
);

create table pets (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  species      text not null check (species in ('dog','cat','other')),
  breed        text not null default '',
  born_on      date not null,          -- first of the birth month; age is derived
  size         text not null check (size in ('small','medium','large','extra_large')),
  time_zone    text not null,          -- IANA id; every "day" for this pet is a day in this zone
  photo_path   text,
  must_not_eat text[] not null default '{}',
  medical      text not null default '',
  notes        jsonb not null default '[]',  -- [{ "title", "body" }] in display order
  vet_clinic   text not null default '',
  vet_phone    text not null default '',
  vet_address  text not null default '',
  created_at   timestamptz not null default now(),
  check (name <> ''),
  check (jsonb_typeof(notes) = 'array')
);

-- One person's relationship to one pet. An invite is a row with joined_at null.
create table pet_relations (
  pet_id     uuid not null references pets on delete cascade,
  person_id  uuid not null references people,
  role       text not null check (role in ('owner','sitter')),
  invited_by uuid references people,   -- null for the person who created the pet
  joined_at  timestamptz,              -- null = invited, not joined yet
  created_at timestamptz not null default now(),
  primary key (pet_id, person_id),     -- a person relates to a pet at most once
  check (invited_by is not null or joined_at is not null),  -- either an invite, or the creator who has joined
  check (invited_by <> person_id)
);

create table care_tasks (
  id           uuid primary key default gen_random_uuid(),
  pet_id       uuid not null references pets on delete cascade,
  kind         text not null check (kind in
               ('food','water','medication','bathroom','walk','play','litter','treat','grooming','custom')),
  title        text not null,
  instructions text not null default '',
  due_time     time not null,          -- once a day, in the pet's timezone
  created_at   timestamptz not null default now(),
  deleted_at   timestamptz,            -- set when the task is deleted; see Deletion
  check ((deleted_at is null) = (title <> '')),   -- a live task always has a title; a deleted one never does
  check (deleted_at is null or instructions = '')
);

-- One row per task per day, created on first claim or completion.
create table task_occurrences (
  task_id      uuid not null references care_tasks on delete cascade,
  day          date not null,          -- a day in the pet's timezone
  claimed_by   uuid references people,
  claimed_at   timestamptz,
  completed_by uuid references people,
  completed_at timestamptz,
  note         text not null default '',   -- what the person who completed it wrote
  primary key (task_id, day),
  check ((claimed_by is null) = (claimed_at is null)),
  check ((completed_by is null) = (completed_at is null)),
  check (claimed_by is not null or completed_by is not null),
  check (note = '' or completed_by is not null)   -- a note belongs to a completion
);

-- Postgres does not index foreign keys on its own; these cover "my pets" and "this pet's routine".
create index on pet_relations (person_id);
create index on care_tasks (pet_id);
