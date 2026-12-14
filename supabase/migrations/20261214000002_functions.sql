-- GymSync v2: helper functions, triggers, and RPCs.
-- Every security definer function pins search_path = '' and fully qualifies names.

create schema private; -- not in the API's exposed schemas
grant usage on schema private to authenticated;

-- ---------------------------------------------------------------------------
-- Helpers used by RLS policies. They return null/false for deactivated users,
-- so a deactivated user's still-valid JWT reaches nothing.
-- ---------------------------------------------------------------------------

create function private.my_role() returns public.app_role
language sql stable security definer set search_path = ''
as $$
  select role from public.profiles
  where id = auth.uid() and deactivated_at is null
$$;

create function private.my_gym() returns uuid
language sql stable security definer set search_path = ''
as $$
  select gym_id from public.profiles
  where id = auth.uid() and deactivated_at is null
$$;

create function private.gym_of(p_user uuid) returns uuid
language sql stable security definer set search_path = ''
as $$
  select gym_id from public.profiles where id = p_user
$$;

-- True when the caller is an active coach assigned to p_member.
create function private.is_my_member(p_member uuid) returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1
    from public.member_details d
    join public.profiles c on c.id = d.coach_id
    where d.member_id = p_member
      and d.coach_id = auth.uid()
      and c.role = 'coach'
      and c.deactivated_at is null
  )
$$;

-- Set-returning versions for read policies: the planner evaluates them once per
-- query and can use member_id indexes, instead of calling a function per row.
create function private.coach_member_ids() returns setof uuid
language sql stable security definer set search_path = ''
as $$
  select d.member_id
  from public.member_details d
  join public.profiles c on c.id = d.coach_id
  where d.coach_id = auth.uid() and c.role = 'coach' and c.deactivated_at is null
$$;

-- Everyone in the caller's gym, but only when the caller is an active owner.
create function private.owner_gym_user_ids() returns setof uuid
language sql stable security definer set search_path = ''
as $$
  select p.id
  from public.profiles p
  join public.profiles o on o.id = auth.uid()
  where o.role = 'owner' and o.deactivated_at is null and p.gym_id = o.gym_id
$$;

-- The calendar date right now at a gym (falls back to Manila when unknown).
create function private.local_today(p_gym uuid) returns date
language sql stable security definer set search_path = ''
as $$
  select (now() at time zone coalesce(
    (select timezone from public.gyms where id = p_gym), 'Asia/Manila'))::date
$$;

alter table public.workout_logs
  alter column performed_on set default private.local_today(private.my_gym());
alter table public.body_measurements
  alter column measured_on set default private.local_today(private.my_gym());

-- Raises unless the caller is an active owner; returns the owner's gym.
create function private.require_owner() returns uuid
language plpgsql stable security definer set search_path = ''
as $$
begin
  if private.my_role() is distinct from 'owner' then
    raise exception 'only the gym owner can do this' using errcode = '42501';
  end if;
  return private.my_gym();
end
$$;

create function private.notify(p_user uuid, p_kind text, p_title text, p_body text, p_link jsonb)
returns void
language sql security definer set search_path = ''
as $$
  insert into public.notifications (user_id, kind, title, body, link)
  values (p_user, p_kind, p_title, p_body, p_link)
$$;

-- ---------------------------------------------------------------------------
-- Sign-up: every new auth user becomes a member. Any role in metadata is ignored.
-- ---------------------------------------------------------------------------

create function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  v_gym uuid;
begin
  -- shortcut: single gym, every sign-up joins the oldest gym; add an invite code when a second gym is real
  select id into v_gym from public.gyms order by created_at, id limit 1;
  if v_gym is null then
    raise exception 'no gym is configured';
  end if;

  insert into public.profiles (id, gym_id, role, username, full_name)
  values (
    new.id,
    v_gym,
    'member',
    lower(new.raw_user_meta_data ->> 'username'),
    new.raw_user_meta_data ->> 'full_name'
  );
  insert into public.member_details (member_id) values (new.id);
  return new;
end
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function private.handle_new_user();

-- ---------------------------------------------------------------------------
-- Small row triggers
-- ---------------------------------------------------------------------------

create function private.set_updated_at() returns trigger
language plpgsql set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end
$$;

create trigger workout_templates_updated_at
before update on public.workout_templates
for each row execute function private.set_updated_at();

-- The server, not the client, stamps when an assignment was answered.
create function private.stamp_assignment_response() returns trigger
language plpgsql set search_path = ''
as $$
begin
  if new.status is distinct from old.status then
    new.responded_at := now();
  end if;
  return new;
end
$$;

create trigger workout_assignments_stamp_response
before update on public.workout_assignments
for each row execute function private.stamp_assignment_response();

-- ---------------------------------------------------------------------------
-- Notification triggers (push delivery via FCM is a later Edge Function)
-- ---------------------------------------------------------------------------

create function private.notify_assignment() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.notify(new.member_id, 'assignment_sent', 'New workout from your coach',
      new.snapshot ->> 'name', jsonb_build_object('assignment_id', new.id));
  elsif new.status is distinct from old.status then
    perform private.notify(new.coach_id, 'assignment_' || new.status::text,
      'Workout ' || new.status::text, new.snapshot ->> 'name',
      jsonb_build_object('assignment_id', new.id));
  end if;
  return null;
end
$$;

create trigger workout_assignments_notify
after insert or update of status on public.workout_assignments
for each row execute function private.notify_assignment();

create function private.notify_workout_logged() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  v_coach uuid;
begin
  select coach_id into v_coach from public.member_details where member_id = new.member_id;
  if v_coach is not null then
    perform private.notify(v_coach, 'workout_logged', 'A member finished a workout', null,
      jsonb_build_object('workout_log_id', new.id, 'member_id', new.member_id));
  end if;
  return null;
end
$$;

create trigger workout_logs_notify
after insert on public.workout_logs
for each row execute function private.notify_workout_logged();

create function private.notify_feedback() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  perform private.notify(new.member_id, 'feedback', 'New feedback from your coach',
    left(new.message, 140), jsonb_build_object('feedback_id', new.id));
  return null;
end
$$;

create trigger feedback_notify
after insert on public.feedback
for each row execute function private.notify_feedback();

revoke execute on all functions in schema private from public, anon, authenticated;
grant execute on function
  private.my_role(), private.my_gym(), private.gym_of(uuid), private.is_my_member(uuid),
  private.coach_member_ids(), private.owner_gym_user_ids(), private.local_today(uuid)
  to authenticated;

-- ---------------------------------------------------------------------------
-- RPCs (public schema, callable by signed-in users only).
-- Each re-checks the caller's role and gym; the client is never trusted.
-- ---------------------------------------------------------------------------

-- Owner promotes a member to coach or demotes a coach to member.
-- Owners are created only by the developer (SQL), never through the app.
create function public.set_user_role(p_user uuid, p_role public.app_role) returns void
language plpgsql security definer set search_path = ''
as $$
declare
  v_gym uuid := private.require_owner();
  v_target public.profiles;
begin
  if p_role = 'owner' then
    raise exception 'owners cannot be created from the app' using errcode = '42501';
  end if;

  select * into v_target from public.profiles where id = p_user for update;
  if v_target.id is null or v_target.gym_id <> v_gym then
    raise exception 'user not found' using errcode = 'P0002';
  end if;
  if v_target.role = 'owner' then
    raise exception 'an owner''s role cannot be changed here' using errcode = '42501';
  end if;
  if v_target.role = p_role then
    return;
  end if;

  update public.profiles set role = p_role where id = p_user;

  if p_role = 'coach' then
    insert into public.coach_details (coach_id) values (p_user) on conflict do nothing;
    update public.member_details set coach_id = null where member_id = p_user;
    -- a new coach starts with no members, even if an old assignment slipped through
    update public.member_details set coach_id = null where coach_id = p_user;
  else
    -- demoted coach: their members become unassigned
    update public.member_details set coach_id = null where coach_id = p_user;
    insert into public.member_details (member_id) values (p_user) on conflict do nothing;
  end if;
end
$$;

create function public.deactivate_user(p_user uuid) returns void
language plpgsql security definer set search_path = ''
as $$
declare
  v_gym uuid := private.require_owner();
  v_target public.profiles;
begin
  select * into v_target from public.profiles where id = p_user for update;
  if v_target.id is null or v_target.gym_id <> v_gym then
    raise exception 'user not found' using errcode = 'P0002';
  end if;
  if v_target.role = 'owner' then
    raise exception 'owners cannot be deactivated here' using errcode = '42501';
  end if;

  update public.profiles set deactivated_at = coalesce(deactivated_at, now()) where id = p_user;
  -- a deactivated coach loses their members; a deactivated member loses their coach
  update public.member_details set coach_id = null where coach_id = p_user or member_id = p_user;
end
$$;

-- p_coach null = unassign.
create function public.assign_coach(p_member uuid, p_coach uuid) returns void
language plpgsql security definer set search_path = ''
as $$
declare
  v_gym uuid := private.require_owner();
begin
  -- for share: a concurrent demote/deactivate waits, so the checks below stay true
  perform 1 from public.profiles
  where id = p_member and gym_id = v_gym and role = 'member' and deactivated_at is null
  for share;
  if not found then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
  if p_coach is not null then
    perform 1 from public.profiles
    where id = p_coach and gym_id = v_gym and role = 'coach' and deactivated_at is null
    for share;
    if not found then
      raise exception 'coach not found' using errcode = 'P0002';
    end if;
  end if;

  update public.member_details set coach_id = p_coach where member_id = p_member;

  if p_coach is not null then
    perform private.notify(p_member, 'coach_assigned', 'You have a new coach', null,
      jsonb_build_object('coach_id', p_coach));
    perform private.notify(p_coach, 'member_assigned', 'You have a new member', null,
      jsonb_build_object('member_id', p_member));
  end if;
end
$$;

-- Records a paid period. The fee is copied from the gym now, so later price
-- changes never alter it. A new period starts after the member's latest one.
create function public.add_membership(p_member uuid, p_months integer) returns uuid
language plpgsql security definer set search_path = ''
as $$
declare
  v_gym uuid := private.require_owner();
  v_fee integer;
  v_start date;
  v_id uuid;
begin
  if p_months is null or p_months not between 1 and 24 then
    raise exception 'months must be between 1 and 24' using errcode = '22023';
  end if;

  -- lock the member so two clicks cannot create overlapping periods
  perform 1 from public.profiles
  where id = p_member and gym_id = v_gym and role = 'member' and deactivated_at is null
  for update;
  if not found then
    raise exception 'member not found' using errcode = 'P0002';
  end if;

  select monthly_fee_centavos into v_fee from public.gyms where id = v_gym;

  -- shortcut: months are calendar months, so a Jan 31 start drifts to the 28th; fine for monthly gym plans
  select greatest(private.local_today(v_gym), coalesce(max(ends_on) + 1, private.local_today(v_gym))) into v_start
  from public.memberships
  where member_id = p_member and voided_at is null;

  insert into public.memberships (member_id, gym_id, starts_on, ends_on, fee_centavos, created_by)
  values (
    p_member, v_gym, v_start,
    (v_start + make_interval(months => p_months) - interval '1 day')::date,
    v_fee * p_months, auth.uid()
  )
  returning id into v_id;

  return v_id;
end
$$;

create function public.void_membership(p_membership uuid, p_reason text) returns void
language plpgsql security definer set search_path = ''
as $$
declare
  v_gym uuid := private.require_owner();
begin
  if p_reason is null or length(trim(p_reason)) = 0 then
    raise exception 'a reason is required' using errcode = '22023';
  end if;

  update public.memberships
  set voided_at = now(), void_reason = trim(p_reason)
  where id = p_membership and gym_id = v_gym and voided_at is null;

  if not found then
    raise exception 'membership not found or already voided' using errcode = 'P0002';
  end if;
end
$$;

-- Coach sends one of their templates to one of their members. The exercises
-- are copied into the assignment so later template edits do not change it.
create function public.send_template(p_template uuid, p_member uuid) returns uuid
language plpgsql security definer set search_path = ''
as $$
declare
  v_snapshot jsonb;
  v_id uuid;
begin
  if private.my_role() is distinct from 'coach' then
    raise exception 'only coaches can send workouts' using errcode = '42501';
  end if;
  if not private.is_my_member(p_member) then
    raise exception 'that member is not assigned to you' using errcode = '42501';
  end if;

  select jsonb_build_object(
    'name', t.name,
    'notes', t.notes,
    'times_per_week', t.times_per_week,
    'exercises', (
      select jsonb_agg(jsonb_build_object(
        'position', e.position, 'name', e.name, 'sets', e.sets, 'reps', e.reps, 'notes', e.notes
      ) order by e.position)
      from public.template_exercises e
      where e.template_id = t.id
    )
  )
  into v_snapshot
  from public.workout_templates t
  where t.id = p_template and t.coach_id = auth.uid();

  if v_snapshot is null then
    raise exception 'template not found' using errcode = 'P0002';
  end if;
  if v_snapshot -> 'exercises' = 'null'::jsonb then
    raise exception 'a template needs at least one exercise' using errcode = '22023';
  end if;

  insert into public.workout_assignments (template_id, coach_id, member_id, snapshot)
  values (p_template, auth.uid(), p_member, v_snapshot)
  returning id into v_id;

  return v_id;
end
$$;

create function public.resolve_report(p_report uuid) returns void
language plpgsql security definer set search_path = ''
as $$
declare
  v_gym uuid := private.require_owner();
begin
  update public.member_reports
  set status = 'resolved', resolved_by = auth.uid(), resolved_at = now()
  where id = p_report and gym_id = v_gym and status = 'pending';

  if not found then
    raise exception 'report not found or already resolved' using errcode = 'P0002';
  end if;
end
$$;

-- A phone that switches accounts keeps its FCM token, so the token moves to the caller.
create function public.register_device_token(p_token text, p_platform text) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  if private.my_role() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;

  insert into public.device_tokens (user_id, token, platform)
  values (auth.uid(), p_token, p_platform)
  on conflict (token) do update
    set user_id = excluded.user_id, platform = excluded.platform, updated_at = now();
end
$$;

revoke execute on function
  public.set_user_role(uuid, public.app_role),
  public.deactivate_user(uuid),
  public.assign_coach(uuid, uuid),
  public.add_membership(uuid, integer),
  public.void_membership(uuid, text),
  public.send_template(uuid, uuid),
  public.resolve_report(uuid),
  public.register_device_token(text, text)
from public, anon;

grant execute on function
  public.set_user_role(uuid, public.app_role),
  public.deactivate_user(uuid),
  public.assign_coach(uuid, uuid),
  public.add_membership(uuid, integer),
  public.void_membership(uuid, text),
  public.send_template(uuid, uuid),
  public.resolve_report(uuid),
  public.register_device_token(text, text)
to authenticated;
