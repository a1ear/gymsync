-- GymSync v2: privileges and row level security.
-- Rule: the anon key ships in every app, so the database itself decides who
-- sees what. Table privileges say WHICH COLUMNS a role may write; RLS says
-- WHICH ROWS. Anything that crosses roles or snapshots money is an RPC.

-- Start from nothing, then grant exactly what is needed.
revoke all on all tables in schema public from anon, authenticated;
alter default privileges in schema public revoke all on tables from anon, authenticated;
alter default privileges in schema public revoke execute on functions from public, anon, authenticated;

grant select on all tables in schema public to authenticated;

grant update (name, address, contact_number, operating_hours, monthly_fee_centavos)
  on public.gyms to authenticated;
grant update (full_name, birthday, sex, avatar_path) on public.profiles to authenticated;
grant update (height_m, goal) on public.member_details to authenticated;
grant update (specialty) on public.coach_details to authenticated;

grant insert (coach_id, name, notes, times_per_week),
      update (name, notes, times_per_week),
      delete
  on public.workout_templates to authenticated;
grant insert (template_id, position, name, sets, reps, notes),
      update (position, name, sets, reps, notes),
      delete
  on public.template_exercises to authenticated;

grant update (status) on public.workout_assignments to authenticated;

grant insert (member_id, assignment_id, performed_on, notes),
      update (assignment_id, performed_on, notes),
      delete
  on public.workout_logs to authenticated;
grant insert (member_id, measured_on, weight_kg),
      update (measured_on, weight_kg),
      delete
  on public.body_measurements to authenticated;

grant insert (coach_id, member_id, workout_log_id, message) on public.feedback to authenticated;
grant insert (member_id, gym_id, report_type, description) on public.member_reports to authenticated;
grant update (read_at) on public.notifications to authenticated;
grant delete on public.device_tokens to authenticated;

-- memberships: read only from clients (add_membership / void_membership RPCs).

alter table public.gyms enable row level security;
alter table public.profiles enable row level security;
alter table public.member_details enable row level security;
alter table public.coach_details enable row level security;
alter table public.memberships enable row level security;
alter table public.workout_templates enable row level security;
alter table public.template_exercises enable row level security;
alter table public.workout_assignments enable row level security;
alter table public.workout_logs enable row level security;
alter table public.body_measurements enable row level security;
alter table public.feedback enable row level security;
alter table public.member_reports enable row level security;
alter table public.notifications enable row level security;
alter table public.device_tokens enable row level security;

-- (select fn()) makes Postgres evaluate the helper once per query, not per row.

-- gyms ---------------------------------------------------------------------
create policy gyms_select on public.gyms for select to authenticated
  using (id = (select private.my_gym()));

create policy gyms_update_owner on public.gyms for update to authenticated
  using ((select private.my_role()) = 'owner' and id = (select private.my_gym()))
  with check (id = (select private.my_gym()));

-- profiles -----------------------------------------------------------------
create policy profiles_select on public.profiles for select to authenticated
  using (
    (select private.my_role()) is not null
    and (
      id = (select auth.uid())
      or id = (select d.coach_id from public.member_details d where d.member_id = (select auth.uid()))
      or id in (select private.coach_member_ids())
      or ((select private.my_role()) = 'owner' and gym_id = (select private.my_gym()))
    )
  );

create policy profiles_update_self on public.profiles for update to authenticated
  using (id = (select auth.uid()) and (select private.my_role()) is not null)
  with check (id = (select auth.uid()));

-- member_details -----------------------------------------------------------
create policy member_details_select on public.member_details for select to authenticated
  using (
    (select private.my_role()) is not null
    and (
      member_id = (select auth.uid())
      or (coach_id = (select auth.uid()) and (select private.my_role()) = 'coach')
      or member_id in (select private.owner_gym_user_ids())
    )
  );

create policy member_details_update_self on public.member_details for update to authenticated
  using (member_id = (select auth.uid()) and (select private.my_role()) = 'member')
  with check (member_id = (select auth.uid()));

-- coach_details ------------------------------------------------------------
create policy coach_details_select on public.coach_details for select to authenticated
  using (
    (select private.my_role()) is not null
    and (
      coach_id = (select auth.uid())
      or coach_id = (select d.coach_id from public.member_details d where d.member_id = (select auth.uid()))
      or ((select private.my_role()) = 'owner' and private.gym_of(coach_id) = (select private.my_gym()))
    )
  );

create policy coach_details_update_self on public.coach_details for update to authenticated
  using (coach_id = (select auth.uid()) and (select private.my_role()) = 'coach')
  with check (coach_id = (select auth.uid()));

-- memberships (no client writes) ------------------------------------------
create policy memberships_select on public.memberships for select to authenticated
  using (
    (member_id = (select auth.uid()) and (select private.my_role()) is not null)
    or ((select private.my_role()) = 'owner' and gym_id = (select private.my_gym()))
  );

-- workout_templates / template_exercises (coach's own) ---------------------
create policy workout_templates_coach on public.workout_templates for all to authenticated
  using (coach_id = (select auth.uid()) and (select private.my_role()) = 'coach')
  with check (coach_id = (select auth.uid()) and (select private.my_role()) = 'coach');

-- The subquery runs under workout_templates RLS, so only the coach's own templates match.
create policy template_exercises_coach on public.template_exercises for all to authenticated
  using (exists (select 1 from public.workout_templates t where t.id = template_id))
  with check (exists (select 1 from public.workout_templates t where t.id = template_id));

-- workout_assignments ------------------------------------------------------
create policy workout_assignments_select on public.workout_assignments for select to authenticated
  using (
    (select private.my_role()) is not null
    and (
      member_id = (select auth.uid())
      or (coach_id = (select auth.uid()) and (select private.my_role()) = 'coach')
      or member_id in (select private.owner_gym_user_ids())
    )
  );

-- Member answers their own pending assignment, once.
create policy workout_assignments_answer on public.workout_assignments for update to authenticated
  using (
    member_id = (select auth.uid())
    and status = 'pending'
    and (select private.my_role()) = 'member'
  )
  with check (member_id = (select auth.uid()) and status in ('accepted', 'rejected'));

-- workout_logs -------------------------------------------------------------
create policy workout_logs_select on public.workout_logs for select to authenticated
  using (
    (select private.my_role()) is not null
    and (
      member_id = (select auth.uid())
      or member_id in (select private.coach_member_ids())
      or member_id in (select private.owner_gym_user_ids())
    )
  );

-- A log may point only at one of the member's own accepted assignments.
create policy workout_logs_own_write on public.workout_logs for all to authenticated
  using (member_id = (select auth.uid()) and (select private.my_role()) = 'member')
  with check (
    member_id = (select auth.uid())
    and (select private.my_role()) = 'member'
    and (
      assignment_id is null
      or exists (
        select 1 from public.workout_assignments a
        where a.id = assignment_id and a.member_id = (select auth.uid()) and a.status = 'accepted'
      )
    )
  );

-- body_measurements --------------------------------------------------------
create policy body_measurements_select on public.body_measurements for select to authenticated
  using (
    (select private.my_role()) is not null
    and (
      member_id = (select auth.uid())
      or member_id in (select private.coach_member_ids())
      or member_id in (select private.owner_gym_user_ids())
    )
  );

create policy body_measurements_own_write on public.body_measurements for all to authenticated
  using (member_id = (select auth.uid()) and (select private.my_role()) = 'member')
  with check (member_id = (select auth.uid()) and (select private.my_role()) = 'member');

-- feedback (insert only; no edits, it is a record) -------------------------
create policy feedback_select on public.feedback for select to authenticated
  using (
    (select private.my_role()) is not null
    and (
      member_id = (select auth.uid())
      or (coach_id = (select auth.uid()) and (select private.my_role()) = 'coach')
      or member_id in (select private.owner_gym_user_ids())
    )
  );

create policy feedback_coach_insert on public.feedback for insert to authenticated
  with check (
    coach_id = (select auth.uid())
    and (select private.my_role()) = 'coach'
    and private.is_my_member(member_id)
    and (
      workout_log_id is null
      or exists (
        select 1 from public.workout_logs l
        where l.id = workout_log_id and l.member_id = feedback.member_id
      )
    )
  );

-- member_reports -----------------------------------------------------------
create policy member_reports_select on public.member_reports for select to authenticated
  using (
    (member_id = (select auth.uid()) and (select private.my_role()) is not null)
    or ((select private.my_role()) = 'owner' and gym_id = (select private.my_gym()))
  );

create policy member_reports_member_insert on public.member_reports for insert to authenticated
  with check (
    member_id = (select auth.uid())
    and (select private.my_role()) = 'member'
    and gym_id = (select private.my_gym())
  );

-- notifications ------------------------------------------------------------
create policy notifications_own_select on public.notifications for select to authenticated
  using (user_id = (select auth.uid()) and (select private.my_role()) is not null);

create policy notifications_own_mark_read on public.notifications for update to authenticated
  using (user_id = (select auth.uid()) and (select private.my_role()) is not null)
  with check (user_id = (select auth.uid()));

-- device_tokens (register via RPC) -----------------------------------------
create policy device_tokens_own_select on public.device_tokens for select to authenticated
  using (user_id = (select auth.uid()) and (select private.my_role()) is not null);

create policy device_tokens_own_delete on public.device_tokens for delete to authenticated
  using (user_id = (select auth.uid()) and (select private.my_role()) is not null);

-- ---------------------------------------------------------------------------
-- Storage: avatars bucket, private, images only, 2 MB.
-- Path is {user id}/{file}. Anyone who can see a profile can see its avatar.
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', false, 2097152, array['image/jpeg', 'image/png', 'image/webp']);

create policy avatars_select on storage.objects for select to authenticated
  using (
    bucket_id = 'avatars'
    and exists (
      select 1 from public.profiles p
      where p.id::text = (storage.foldername(name))[1]
    )
  );

create policy avatars_insert_own on storage.objects for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (select private.my_role()) is not null
  );

create policy avatars_update_own on storage.objects for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (select private.my_role()) is not null
  )
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy avatars_delete_own on storage.objects for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (select private.my_role()) is not null
  );
