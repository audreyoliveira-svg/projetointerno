-- Cacttus Growth OS - MVP schema (Supabase/Postgres)
-- Execute in Supabase SQL editor

create extension if not exists pgcrypto;

create type app_role as enum ('admin','leader','member');
create type project_status as enum ('active','inactive');
create type goal_status as enum ('not_started','in_progress','done','paused');
create type feedback_type as enum ('recognition','development');
create type score_status as enum ('solid_growth','accelerated_growth','needs_support');

create table if not exists profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  role app_role not null default 'member',
  leader_id uuid references profiles(user_id),
  hourly_cost numeric(12,2),
  level text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists projects (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  status project_status not null default 'active',
  revenue_expected numeric(14,2),
  revenue_actual numeric(14,2),
  margin_target numeric(5,2),
  created_by uuid not null references profiles(user_id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists time_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(user_id),
  project_id uuid not null references projects(id),
  date date not null,
  start_time time not null,
  end_time time not null,
  shift text not null check (shift in ('morning','afternoon')),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists time_entry_audit (
  id uuid primary key default gen_random_uuid(),
  time_entry_id uuid not null references time_entries(id) on delete cascade,
  changed_by uuid not null references profiles(user_id),
  changes_json jsonb not null,
  created_at timestamptz not null default now()
);

create table if not exists idps (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(user_id),
  year int not null,
  created_at timestamptz not null default now(),
  unique (user_id, year)
);

create table if not exists idp_goals (
  id uuid primary key default gen_random_uuid(),
  idp_id uuid not null references idps(id) on delete cascade,
  title text not null,
  category text not null,
  start_date date,
  end_date date,
  status goal_status not null default 'not_started',
  progress_pct int not null default 0 check (progress_pct between 0 and 100),
  comments text
);

create table if not exists feedbacks (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references profiles(user_id),
  receiver_id uuid not null references profiles(user_id),
  category text not null,
  type feedback_type not null,
  text text not null,
  created_at timestamptz not null default now()
);

create table if not exists one_on_ones (
  id uuid primary key default gen_random_uuid(),
  leader_id uuid not null references profiles(user_id),
  user_id uuid not null references profiles(user_id),
  date date not null,
  agenda text,
  summary text,
  next_steps text,
  created_at timestamptz not null default now()
);

create table if not exists quarterly_reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(user_id),
  year int not null,
  quarter int not null check (quarter between 1 and 4),
  self_review text,
  leader_review text,
  next_plan text,
  created_at timestamptz not null default now(),
  unique (user_id, year, quarter)
);

create table if not exists performance_scores (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(user_id),
  year int not null,
  quarter int not null check (quarter between 1 and 4),
  total numeric(5,2) not null,
  dev numeric(5,2) not null,
  exec numeric(5,2) not null,
  culture numeric(5,2) not null,
  strategic numeric(5,2) not null,
  trend numeric(5,2),
  status score_status not null,
  created_at timestamptz not null default now(),
  unique (user_id, year, quarter)
);

-- Helpers
create or replace function current_user_role()
returns app_role language sql stable as $$
  select role from profiles where user_id = auth.uid()
$$;

create or replace function is_leader_of(target_user uuid)
returns boolean language sql stable as $$
  select exists (
    select 1
    from profiles p
    where p.user_id = target_user
      and p.leader_id = auth.uid()
  )
$$;

-- Time entry hard rules
create or replace function validate_time_entry()
returns trigger language plpgsql as $$
declare
  overlap_exists boolean;
begin
  if new.end_time <= new.start_time then
    raise exception 'end_time must be greater than start_time';
  end if;

  if new.shift = 'morning' and not (new.start_time >= time '07:00' and new.end_time <= time '12:59') then
    raise exception 'morning shift must be between 07:00 and 12:59';
  end if;

  if new.shift = 'afternoon' and not (new.start_time >= time '13:00' and new.end_time <= time '20:00') then
    raise exception 'afternoon shift must be between 13:00 and 20:00';
  end if;

  if (extract(epoch from (new.end_time - new.start_time)) / 3600.0) >= 8 then
    raise exception 'single block cannot be >= 8h';
  end if;

  select exists (
    select 1
    from time_entries te
    where te.user_id = new.user_id
      and te.date = new.date
      and te.id <> coalesce(new.id, gen_random_uuid())
      and (new.start_time, new.end_time) overlaps (te.start_time, te.end_time)
  ) into overlap_exists;

  if overlap_exists then
    raise exception 'time overlap is not allowed';
  end if;

  return new;
end $$;

create trigger trg_validate_time_entry
before insert or update on time_entries
for each row execute function validate_time_entry();

create or replace function audit_time_entry_changes()
returns trigger language plpgsql as $$
begin
  insert into time_entry_audit (time_entry_id, changed_by, changes_json)
  values (
    new.id,
    auth.uid(),
    jsonb_build_object('old', to_jsonb(old), 'new', to_jsonb(new))
  );
  return new;
end $$;

create trigger trg_audit_time_entry
after update on time_entries
for each row execute function audit_time_entry_changes();

-- RLS
alter table profiles enable row level security;
alter table projects enable row level security;
alter table time_entries enable row level security;
alter table time_entry_audit enable row level security;
alter table idps enable row level security;
alter table idp_goals enable row level security;
alter table feedbacks enable row level security;
alter table one_on_ones enable row level security;
alter table quarterly_reviews enable row level security;
alter table performance_scores enable row level security;

-- profiles
create policy profiles_self_or_leader_or_admin on profiles
for select using (
  user_id = auth.uid() or is_leader_of(user_id) or current_user_role() = 'admin'
);

-- projects
create policy projects_read_all_authenticated on projects
for select using (auth.role() = 'authenticated');
create policy projects_write_leader_admin on projects
for all using (current_user_role() in ('leader','admin'))
with check (current_user_role() in ('leader','admin'));

-- time_entries
create policy time_entries_own_or_team_or_admin on time_entries
for select using (
  user_id = auth.uid() or is_leader_of(user_id) or current_user_role() = 'admin'
);
create policy time_entries_insert_own on time_entries
for insert with check (user_id = auth.uid());
create policy time_entries_update_with_deadline on time_entries
for update using (
  user_id = auth.uid()
  and date = current_date
  and now()::time <= time '23:59'
  or is_leader_of(user_id)
  or current_user_role() = 'admin'
);

-- feedbacks private: receiver + author + admin
create policy feedbacks_private_visibility on feedbacks
for select using (
  receiver_id = auth.uid() or author_id = auth.uid() or current_user_role() = 'admin'
);
create policy feedbacks_insert_authenticated on feedbacks
for insert with check (author_id = auth.uid());

-- idp + goals
create policy idps_own_team_admin on idps
for select using (
  user_id = auth.uid() or is_leader_of(user_id) or current_user_role() = 'admin'
);
create policy idps_insert_own on idps
for insert with check (user_id = auth.uid() or current_user_role() in ('leader','admin'));

create policy goals_visibility_via_idp on idp_goals
for select using (
  exists (
    select 1 from idps i
    where i.id = idp_id
      and (i.user_id = auth.uid() or is_leader_of(i.user_id) or current_user_role() = 'admin')
  )
);

-- one-on-ones
create policy one_on_ones_visibility on one_on_ones
for select using (
  user_id = auth.uid() or leader_id = auth.uid() or current_user_role() = 'admin'
);

-- quarterly reviews
create policy quarterly_reviews_visibility on quarterly_reviews
for select using (
  user_id = auth.uid() or is_leader_of(user_id) or current_user_role() = 'admin'
);

-- scores: only leader/admin can read numeric score
create policy scores_leader_admin_only on performance_scores
for select using (
  is_leader_of(user_id) or current_user_role() in ('leader','admin')
);
