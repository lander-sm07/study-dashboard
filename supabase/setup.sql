-- Study dashboard: complete database setup.
-- Supabase > SQL Editor > New query > paste ALL of this > Run. You should see "Success. No rows returned".
-- Safe to run again: it only creates what's missing.


create table if not exists courses (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  name        text not null,
  color       text not null default '#6CC4FF',
  canvas_url  text,
  site_url    text,
  sort        int  not null default 0,
  created_at  timestamptz not null default now(),
  unique (user_id, name)
);

create table if not exists tasks (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null default auth.uid() references auth.users on delete cascade,
  title           text not null,
  course          text,
  kind            text not null default 'deadline' check (kind in ('deadline','exam','todo')),
  due_date        date,
  due_time        time,
  status          text not null default 'todo' check (status in ('todo','working','done')),
  starred         boolean not null default false,
  notes           text,
  reminders_sent  text[] not null default '{}',
  created_at      timestamptz not null default now(),
  completed_at    timestamptz
);
create index if not exists tasks_due_idx on tasks (due_date);

create table if not exists notes (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  text        text not null,
  created_at  timestamptz not null default now()
);

-- Used only by the reminder job (service key), e.g. "last morning digest sent".
create table if not exists meta (
  key   text primary key,
  value text
);

-- Security: you can only see/edit your own rows. The reminder job uses the
-- service key, which bypasses these rules.
alter table courses enable row level security;
alter table tasks   enable row level security;
alter table notes   enable row level security;
alter table meta    enable row level security;  -- no policies = not reachable from the website

drop policy if exists "own courses" on courses;
drop policy if exists "own tasks"   on tasks;
drop policy if exists "own notes"   on notes;
create policy "own courses" on courses for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own tasks"   on tasks   for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own notes"   on notes   for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Newer Supabase projects don't give the website access to new tables automatically.
grant usage on schema public to authenticated, service_role;
grant select, insert, update, delete on courses, tasks, notes to authenticated;
grant all on courses, tasks, notes, meta to service_role;

-- ── Exam planner, settings, Canvas ──

-- The one user of this app (used by the Canvas sync job, which runs without a login)
create or replace function public.first_user() returns uuid
language sql stable security definer set search_path = public, auth
as $$ select id from auth.users order by created_at limit 1 $$;

-- Exam planner: what you'll study on which day
create table if not exists study_plan (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  date        date not null,
  course      text,
  topic       text,
  done        boolean not null default false,
  created_at  timestamptz not null default now()
);
create index if not exists study_plan_date_idx on study_plan (date);

-- Small per-user settings (e.g. exam period start/end)
create table if not exists settings (
  user_id  uuid not null default auth.uid() references auth.users on delete cascade,
  key      text not null,
  value    text,
  primary key (user_id, key)
);

-- Assignments seen in your Canvas calendar feed
create table if not exists canvas_items (
  uid          text primary key,
  user_id      uuid not null default public.first_user() references auth.users on delete cascade,
  title        text not null,
  course       text,
  url          text,
  due_at       timestamptz,
  all_day      boolean not null default false,
  seen         boolean not null default false,
  task_id      uuid,
  first_seen   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

alter table study_plan   enable row level security;
alter table settings     enable row level security;
alter table canvas_items enable row level security;

drop policy if exists "own study"    on study_plan;
drop policy if exists "own settings" on settings;
drop policy if exists "own canvas"   on canvas_items;
create policy "own study"    on study_plan   for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own settings" on settings     for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own canvas"   on canvas_items for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select, insert, update, delete on study_plan, settings to authenticated;
grant select, update on canvas_items to authenticated;
grant all on study_plan, settings, canvas_items to service_role;
grant execute on function public.first_user() to service_role;

-- ── Chapters ──

create table if not exists chapters (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  course      text not null,
  title       text not null,
  sort        int  not null default 0,
  stage       smallint not null default 0 check (stage between 0 and 3),  -- 0 not started, 1 summarized, 2 studied, 3 revised
  created_at  timestamptz not null default now()
);
create index if not exists chapters_course_idx on chapters (course, sort);

alter table chapters enable row level security;
drop policy if exists "own chapters" on chapters;
create policy "own chapters" on chapters for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, update, delete on chapters to authenticated;
grant all on chapters to service_role;

-- Study blocks can now point at chapters and say what you'll do with them (1 summarize, 2 study, 3 revise)
alter table study_plan add column if not exists chapter_ids uuid[] not null default '{}';
alter table study_plan add column if not exists stage smallint check (stage between 1 and 3);
