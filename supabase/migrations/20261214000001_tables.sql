-- GymSync v2: tables, constraints, indexes.
-- Spec: docs/schema-plan.md (approved 2026-12-12).

create type public.app_role as enum ('member', 'coach', 'owner');
create type public.assignment_status as enum ('pending', 'accepted', 'rejected');
create type public.report_type as enum ('coach', 'facility', 'app', 'other');
create type public.report_status as enum ('pending', 'resolved');

create table public.gyms (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(name) between 1 and 200),
  address text check (length(address) <= 300),
  contact_number text check (length(contact_number) <= 30),
  operating_hours text check (length(operating_hours) <= 100),
  monthly_fee_centavos integer not null check (monthly_fee_centavos >= 0),
  -- "today" for memberships and logs is the gym's local date, not UTC
  timezone text not null default 'Asia/Manila',
  created_at timestamptz not null default now()
);

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  gym_id uuid not null references public.gyms (id),
  role public.app_role not null default 'member',
  username text not null unique check (username ~ '^[a-z0-9_]{3,30}$'),
  full_name text not null check (length(full_name) between 1 and 120),
  birthday date,
  sex text check (sex in ('male', 'female', 'other')),
  -- avatars live at avatars/{profile id}/..., so a user cannot point at someone else's file
  avatar_path text check (avatar_path is null or avatar_path like id::text || '/%'),
  deactivated_at timestamptz,
  created_at timestamptz not null default now()
);
create index profiles_gym_id_idx on public.profiles (gym_id);

create table public.member_details (
  member_id uuid primary key references public.profiles (id) on delete cascade,
  coach_id uuid references public.profiles (id) on delete set null,
  height_m numeric(4, 2) check (height_m between 0.5 and 2.8),
  goal text check (length(goal) <= 500)
);
create index member_details_coach_id_idx on public.member_details (coach_id);

create table public.coach_details (
  coach_id uuid primary key references public.profiles (id) on delete cascade,
  specialty text check (length(specialty) <= 200)
);

-- One row per paid period. Never updated except to void; the fee is a snapshot.
-- on delete restrict: deleting a user must not erase money records.
create table public.memberships (
  id uuid primary key default gen_random_uuid(),
  member_id uuid not null references public.profiles (id) on delete restrict,
  gym_id uuid not null references public.gyms (id),
  starts_on date not null,
  ends_on date not null, -- last day covered, inclusive
  fee_centavos integer not null check (fee_centavos >= 0),
  created_by uuid not null references public.profiles (id) on delete restrict,
  created_at timestamptz not null default now(),
  voided_at timestamptz,
  void_reason text check (length(void_reason) between 1 and 500),
  check (ends_on > starts_on),
  check ((voided_at is null) = (void_reason is null))
);
create index memberships_member_id_idx on public.memberships (member_id);
create index memberships_gym_id_idx on public.memberships (gym_id);
create index memberships_created_by_idx on public.memberships (created_by);

create table public.workout_templates (
  id uuid primary key default gen_random_uuid(),
  coach_id uuid not null references public.profiles (id) on delete cascade,
  name text not null check (length(name) between 1 and 120),
  notes text check (length(notes) <= 1000),
  times_per_week smallint check (times_per_week between 1 and 7),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index workout_templates_coach_id_idx on public.workout_templates (coach_id);

create table public.template_exercises (
  id uuid primary key default gen_random_uuid(),
  template_id uuid not null references public.workout_templates (id) on delete cascade,
  position smallint not null check (position >= 1),
  name text not null check (length(name) between 1 and 120),
  sets smallint check (sets between 1 and 20),
  reps smallint check (reps between 1 and 200),
  notes text check (length(notes) <= 500),
  unique (template_id, position)
);

-- A template sent to one member, frozen at send time in `snapshot`.
create table public.workout_assignments (
  id uuid primary key default gen_random_uuid(),
  template_id uuid references public.workout_templates (id) on delete set null,
  -- restrict: deleting a coach must not erase members' history; deactivate instead
  coach_id uuid not null references public.profiles (id) on delete restrict,
  member_id uuid not null references public.profiles (id) on delete cascade,
  snapshot jsonb not null,
  status public.assignment_status not null default 'pending',
  sent_at timestamptz not null default now(),
  responded_at timestamptz,
  check ((status = 'pending') = (responded_at is null))
);
create index workout_assignments_template_id_idx on public.workout_assignments (template_id);
create index workout_assignments_coach_id_idx on public.workout_assignments (coach_id);
create index workout_assignments_member_id_idx on public.workout_assignments (member_id);

create table public.workout_logs (
  id uuid primary key default gen_random_uuid(),
  member_id uuid not null references public.profiles (id) on delete cascade,
  assignment_id uuid references public.workout_assignments (id) on delete set null,
  performed_on date not null, -- default set in functions migration (gym-local date)
  notes text check (length(notes) <= 1000),
  created_at timestamptz not null default now()
);
create index workout_logs_member_date_idx on public.workout_logs (member_id, performed_on);
create index workout_logs_assignment_id_idx on public.workout_logs (assignment_id);

create table public.body_measurements (
  id uuid primary key default gen_random_uuid(),
  member_id uuid not null references public.profiles (id) on delete cascade,
  measured_on date not null, -- default set in functions migration (gym-local date)
  weight_kg numeric(5, 2) not null check (weight_kg between 20 and 400),
  unique (member_id, measured_on)
);

create table public.feedback (
  id uuid primary key default gen_random_uuid(),
  coach_id uuid not null references public.profiles (id) on delete restrict,
  member_id uuid not null references public.profiles (id) on delete cascade,
  workout_log_id uuid references public.workout_logs (id) on delete set null,
  message text not null check (length(message) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index feedback_coach_id_idx on public.feedback (coach_id);
create index feedback_member_id_idx on public.feedback (member_id);
create index feedback_workout_log_id_idx on public.feedback (workout_log_id);

create table public.member_reports (
  id uuid primary key default gen_random_uuid(),
  member_id uuid not null references public.profiles (id) on delete cascade,
  gym_id uuid not null references public.gyms (id),
  report_type public.report_type not null,
  description text not null check (length(description) between 1 and 2000),
  status public.report_status not null default 'pending',
  resolved_by uuid references public.profiles (id) on delete set null,
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  check ((status = 'resolved') = (resolved_at is not null))
);
create index member_reports_member_id_idx on public.member_reports (member_id);
create index member_reports_gym_id_idx on public.member_reports (gym_id);
create index member_reports_resolved_by_idx on public.member_reports (resolved_by);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  kind text not null,
  title text not null,
  body text,
  link jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);
create index notifications_user_created_idx on public.notifications (user_id, created_at desc);

create table public.device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  token text not null unique check (length(token) between 1 and 4096),
  platform text not null check (platform in ('android', 'ios', 'web')),
  updated_at timestamptz not null default now()
);
create index device_tokens_user_id_idx on public.device_tokens (user_id);

-- Status is derived from dates (in the gym's timezone), never stored.
-- security_invoker: the caller's RLS applies to both tables.
create view public.membership_status with (security_invoker = true) as
select
  m.*,
  case
    when m.voided_at is not null then 'voided'
    when t.today < m.starts_on then 'upcoming'
    when t.today > m.ends_on then 'expired'
    when m.ends_on - t.today <= 7 then 'expiring'
    else 'active'
  end as status
from public.memberships m
join public.gyms g on g.id = m.gym_id
cross join lateral (select (now() at time zone g.timezone)::date as today) t;
