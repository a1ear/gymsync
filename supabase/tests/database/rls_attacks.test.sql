-- Attack tests for docs/schema-plan.md section 5. Run: npx supabase test db
-- Uses the fixed ids from supabase/seed.sql. Everything rolls back at the end.
--
-- To act as a user: reset role, set the JWT claims, then switch to `authenticated`.
-- ids: O1/O2 owners a…1/a…2, C1/C2 coaches c…1/c…2, M1..M4 members b…1..b…4,
--      G1/G2 gyms 1…1/1…2, T1 (C1) / T2 (C2) templates d…1/d…2,
--      A1 M1 accepted e…1, A2 M1 pending e…2, A3 M2 pending e…3

begin;
create extension if not exists pgtap with schema extensions;
select no_plan();

-- avatar fixtures for member 2 and member 3 (inserted as the database owner)
insert into storage.objects (bucket_id, name) values
  ('avatars', 'b0000000-0000-0000-0000-000000000002/pic.png'), ('avatars', 'b0000000-0000-0000-0000-000000000003/pic.png');

-- ===========================================================================
-- Member 1 (Ana, coach = C1)
-- ===========================================================================
select set_config('request.jwt.claims', '{"sub":"b0000000-0000-0000-0000-000000000001","role":"authenticated"}', true);
set local role authenticated;

select isnt_empty($$select 1 from public.workout_logs where member_id = 'b0000000-0000-0000-0000-000000000001'$$,
  'member reads own workout logs');
select is_empty($$select 1 from public.workout_logs where member_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'member A cannot read member B workout logs');
select is_empty($$select 1 from public.body_measurements where member_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'member A cannot read member B measurements');
select is_empty($$select 1 from public.feedback where member_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'member A cannot read member B feedback');
select is_empty($$select 1 from public.memberships where member_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'member A cannot read member B memberships');
select is_empty($$select 1 from public.membership_status where member_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'membership_status view applies the caller''s RLS');
select is_empty($$select 1 from public.workout_assignments where member_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'member A cannot read member B assignments');
select is_empty($$select 1 from public.notifications where user_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'member A cannot read member B notifications');
select is_empty($$select 1 from public.member_reports where member_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'member A cannot read member B reports');
select is((select count(*)::int from public.profiles), 2,
  'member sees only self and own coach in profiles');

select throws_ok($$update public.profiles set role = 'coach' where id = auth.uid()$$,
  '42501', null, 'member cannot promote self');
select throws_ok($$update public.profiles set gym_id = '10000000-0000-0000-0000-000000000002' where id = auth.uid()$$,
  '42501', null, 'member cannot move self to another gym');
select throws_ok($$update public.member_details set coach_id = 'c0000000-0000-0000-0000-000000000002' where member_id = auth.uid()$$,
  '42501', null, 'member cannot change own coach');
select throws_ok($$update public.profiles set avatar_path = 'b0000000-0000-0000-0000-000000000002/x.png' where id = auth.uid()$$,
  '23514', null, 'member cannot point avatar at another user''s file');

select is_empty($$update public.workout_assignments set status = 'accepted' where id = 'e0000000-0000-0000-0000-000000000003' returning id$$,
  'member cannot answer another member''s assignment');
select is_empty($$update public.workout_assignments set status = 'rejected' where id = 'e0000000-0000-0000-0000-000000000001' returning id$$,
  'member cannot re-answer an assignment');
select throws_ok($$update public.workout_assignments set responded_at = now() where id = 'e0000000-0000-0000-0000-000000000002'$$,
  '42501', null, 'member cannot set responded_at');
select throws_ok($$update public.workout_assignments set snapshot = '{}' where id = 'e0000000-0000-0000-0000-000000000002'$$,
  '42501', null, 'member cannot edit an assignment snapshot');
select isnt_empty($$update public.workout_assignments set status = 'accepted' where id = 'e0000000-0000-0000-0000-000000000002' returning id$$,
  'member accepts own pending assignment');

select throws_ok($$insert into public.memberships (member_id, gym_id, starts_on, ends_on, fee_centavos, created_by)
  values (auth.uid(), '10000000-0000-0000-0000-000000000001', current_date, current_date + 30, 0, auth.uid())$$,
  '42501', null, 'member cannot insert a membership');
select throws_ok($$insert into public.notifications (user_id, kind, title) values (auth.uid(), 'x', 'x')$$,
  '42501', null, 'member cannot insert a notification');
select throws_ok($$select public.add_membership('b0000000-0000-0000-0000-000000000001', 1)$$,
  '42501', null, 'member cannot call add_membership');
select throws_ok($$select public.set_user_role('b0000000-0000-0000-0000-000000000001', 'coach')$$,
  '42501', null, 'member cannot call set_user_role');

select throws_ok($$insert into public.workout_logs (member_id) values ('b0000000-0000-0000-0000-000000000002')$$,
  '42501', null, 'member cannot log a workout for someone else');
select throws_ok($$insert into public.workout_logs (member_id, assignment_id) values (auth.uid(), 'e0000000-0000-0000-0000-000000000003')$$,
  '42501', null, 'member cannot log against another member''s assignment');
select lives_ok($$insert into public.workout_logs (member_id, assignment_id) values (auth.uid(), 'e0000000-0000-0000-0000-000000000001')$$,
  'member logs against own accepted assignment');

select throws_ok($$insert into public.member_reports (member_id, gym_id, report_type, description, status)
  values (auth.uid(), '10000000-0000-0000-0000-000000000001', 'app', 'x', 'resolved')$$,
  '42501', null, 'member cannot file a report as already resolved');
select throws_ok($$insert into public.member_reports (member_id, gym_id, report_type, description)
  values (auth.uid(), '10000000-0000-0000-0000-000000000002', 'app', 'x')$$,
  '42501', null, 'member cannot file a report to another gym');
select lives_ok($$insert into public.member_reports (member_id, gym_id, report_type, description)
  values (auth.uid(), '10000000-0000-0000-0000-000000000001', 'app', 'Chart does not load')$$,
  'member files a report to own gym');

select lives_ok($$insert into storage.objects (bucket_id, name) values ('avatars', 'b0000000-0000-0000-0000-000000000001/me.png')$$,
  'member uploads into own avatar folder');
select throws_ok($$insert into storage.objects (bucket_id, name) values ('avatars', 'b0000000-0000-0000-0000-000000000002/x.png')$$,
  '42501', null, 'member cannot upload into another user''s avatar folder');
select is_empty($$select 1 from storage.objects where bucket_id = 'avatars' and name like 'b0000000-0000-0000-0000-000000000002/%'$$,
  'member cannot see an unrelated member''s avatar');
select is_empty($$update storage.objects set metadata = '{}' where bucket_id = 'avatars' and name like 'b0000000-0000-0000-0000-000000000002/%' returning name$$,
  'member cannot overwrite another user''s avatar');
-- avatar delete is not testable in SQL: storage blocks direct deletes (Storage API only)
select is_empty($$update public.notifications set read_at = now() where user_id = 'b0000000-0000-0000-0000-000000000002' returning id$$,
  'member cannot mark another user''s notification read');

reset role;

select isnt((select responded_at from public.workout_assignments where id = 'e0000000-0000-0000-0000-000000000002'), null,
  'server stamps responded_at when a member answers');

-- Sign-up with a forged role in metadata (as GoTrue would insert it)
insert into auth.users (id, aud, role, email, raw_user_meta_data)
values ('f0000000-0000-0000-0000-000000000001', 'authenticated', 'authenticated', 'sneaky@gymsync.test',
        '{"username":"sneaky","full_name":"Sneaky","role":"owner"}');
select is((select role from public.profiles where id = 'f0000000-0000-0000-0000-000000000001'), 'member'::public.app_role,
  'role in sign-up metadata is ignored');

-- ===========================================================================
-- Coach 1 (Marco, member = M1)
-- ===========================================================================
select set_config('request.jwt.claims', '{"sub":"c0000000-0000-0000-0000-000000000001","role":"authenticated"}', true);
set local role authenticated;

select isnt_empty($$select 1 from public.workout_logs where member_id = 'b0000000-0000-0000-0000-000000000001'$$,
  'coach reads assigned member logs');
select is_empty($$select 1 from public.workout_logs where member_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'coach cannot read an unassigned member''s logs');
select is_empty($$select 1 from public.body_measurements where member_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'coach cannot read an unassigned member''s measurements');
select is_empty($$select 1 from public.profiles where id = 'b0000000-0000-0000-0000-000000000002'$$,
  'coach cannot read an unassigned member''s profile');
select is_empty($$select 1 from public.memberships$$,
  'coach cannot read memberships');

select throws_ok($$select public.send_template('d0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000002')$$,
  '42501', null, 'coach cannot send a template to another coach''s member');
select throws_ok($$select public.send_template('d0000000-0000-0000-0000-000000000002', 'b0000000-0000-0000-0000-000000000001')$$,
  'P0002', null, 'coach cannot send another coach''s template');
select is_empty($$select 1 from public.workout_templates where id = 'd0000000-0000-0000-0000-000000000002'$$,
  'coach cannot read another coach''s templates');
select is_empty($$update public.workout_templates set name = 'hacked' where id = 'd0000000-0000-0000-0000-000000000002' returning id$$,
  'coach cannot edit another coach''s template');
select throws_ok($$insert into public.template_exercises (template_id, position, name) values ('d0000000-0000-0000-0000-000000000002', 9, 'x')$$,
  '42501', null, 'coach cannot add exercises to another coach''s template');
select throws_ok($$insert into public.workout_templates (coach_id, name) values ('c0000000-0000-0000-0000-000000000002', 'x')$$,
  '42501', null, 'coach cannot create a template owned by another coach');

select throws_ok($$insert into public.feedback (coach_id, member_id, message) values (auth.uid(), 'b0000000-0000-0000-0000-000000000002', 'hi')$$,
  '42501', null, 'coach cannot give feedback to an unassigned member');
select lives_ok($$insert into public.feedback (coach_id, member_id, message) values (auth.uid(), 'b0000000-0000-0000-0000-000000000001', 'Nice work')$$,
  'coach gives feedback to assigned member');
select throws_ok($$update public.feedback set message = 'edited' where coach_id = auth.uid()$$,
  '42501', null, 'feedback cannot be edited after it is given');

select lives_ok($$update public.workout_templates set name = 'Upper Body B' where id = 'd0000000-0000-0000-0000-000000000001'$$,
  'coach edits own template');
select is((select snapshot ->> 'name' from public.workout_assignments where id = 'e0000000-0000-0000-0000-000000000001'), 'Upper Body A',
  'editing a template does not change an already-sent assignment');
select isnt_empty($$select public.send_template('d0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001')$$,
  'coach sends own template to own member');
select is_empty($$update public.workout_assignments set status = 'accepted' where coach_id = auth.uid() and status = 'pending' returning id$$,
  'coach cannot answer an assignment on the member''s behalf');
select is_empty($$select 1 from public.template_exercises where template_id = 'd0000000-0000-0000-0000-000000000002'$$,
  'coach cannot read another coach''s exercises');

reset role;

-- ===========================================================================
-- Owner 1 (Iris, gym 1)
-- ===========================================================================
select set_config('request.jwt.claims', '{"sub":"a0000000-0000-0000-0000-000000000001","role":"authenticated"}', true);
set local role authenticated;

select is((select count(*)::int from public.gyms), 1, 'owner sees only own gym');
select is_empty($$select 1 from public.profiles where gym_id = '10000000-0000-0000-0000-000000000002'$$,
  'owner of gym 1 cannot read gym 2 profiles');
select is_empty($$select 1 from public.memberships where gym_id = '10000000-0000-0000-0000-000000000002'$$,
  'owner of gym 1 cannot read gym 2 memberships');
select is_empty($$update public.gyms set name = 'hacked' where id = '10000000-0000-0000-0000-000000000002' returning id$$,
  'owner of gym 1 cannot edit gym 2');
select throws_ok($$select public.add_membership('b0000000-0000-0000-0000-000000000004', 1)$$,
  'P0002', null, 'owner of gym 1 cannot add a membership in gym 2');
select isnt_empty($$select 1 from public.workout_logs where member_id = 'b0000000-0000-0000-0000-000000000002'$$,
  'owner reads member progress in own gym');

select lives_ok($$update public.gyms set monthly_fee_centavos = 999900 where id = '10000000-0000-0000-0000-000000000001'$$,
  'owner changes the monthly fee');
select is((select fee_centavos from public.memberships where member_id = 'b0000000-0000-0000-0000-000000000001'), 150000,
  'changing the gym fee does not change existing memberships');
-- create first, read in a later statement (a statement cannot see rows it inserts itself)
select set_config('test.new_membership', public.add_membership('b0000000-0000-0000-0000-000000000003', 2)::text, true);
select is((select fee_centavos from public.memberships where id = current_setting('test.new_membership')::uuid), 1999800,
  'new membership snapshots current fee x months');
select is((select ends_on - starts_on from public.memberships where id = current_setting('test.new_membership')::uuid) between 58 and 61, true,
  'a 2-month membership covers about two months');
select throws_ok($$update public.memberships set fee_centavos = 0$$,
  '42501', null, 'owner cannot edit a membership directly');
select throws_ok($$delete from public.memberships$$,
  '42501', null, 'owner cannot delete memberships');

select throws_ok($$select public.set_user_role('b0000000-0000-0000-0000-000000000001', 'owner')$$,
  '42501', null, 'owner cannot create another owner from the app');
select throws_ok($$update public.profiles set role = 'coach' where id = 'b0000000-0000-0000-0000-000000000003'$$,
  '42501', null, 'owner cannot change roles by direct update');

select is_empty(format('select 1 from public.%I where member_id = %L', t, 'b0000000-0000-0000-0000-000000000004'),
  'owner of gym 1 cannot read gym 2 ' || t)
from unnest(array['member_details', 'workout_assignments', 'workout_logs', 'body_measurements',
                  'feedback', 'member_reports', 'membership_status']) as t;
select is_empty($$select 1 from public.coach_details where coach_id = 'c0000000-0000-0000-0000-000000000003'$$,
  'owner of gym 1 cannot read gym 2 coach details');
select throws_ok($$select public.void_membership((select id from public.memberships where member_id = 'b0000000-0000-0000-0000-000000000004'), 'x')$$,
  'P0002', null, 'owner of gym 1 cannot void a gym 2 membership');
select throws_ok($$select public.resolve_report((select id from public.member_reports where gym_id = '10000000-0000-0000-0000-000000000002'))$$,
  'P0002', null, 'owner of gym 1 cannot resolve a gym 2 report');
select throws_ok($$select public.deactivate_user(auth.uid())$$,
  '42501', null, 'owner cannot deactivate themselves');
select throws_ok($$select public.set_user_role(auth.uid(), 'member')$$,
  '42501', null, 'owner cannot demote themselves');
select throws_ok($$select public.assign_coach('b0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000002')$$,
  'P0002', null, 'owner cannot make a member someone''s coach');
select throws_ok($$select public.assign_coach('b0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000003')$$,
  'P0002', null, 'owner cannot assign a coach from another gym');

select lives_ok($$select public.assign_coach('b0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000002')$$,
  'owner moves member 1 to coach 2');
select lives_ok($$select public.deactivate_user('b0000000-0000-0000-0000-000000000003')$$,
  'owner deactivates member 3');
select lives_ok($$select public.set_user_role('c0000000-0000-0000-0000-000000000002', 'member')$$,
  'owner demotes coach 2');
select is_empty($$select 1 from public.member_details where coach_id = 'c0000000-0000-0000-0000-000000000002'$$,
  'demoting a coach unassigns all of their members');

reset role;

-- Coach 1 right after losing member 1
select set_config('request.jwt.claims', '{"sub":"c0000000-0000-0000-0000-000000000001","role":"authenticated"}', true);
set local role authenticated;
select is_empty($$select 1 from public.workout_logs where member_id = 'b0000000-0000-0000-0000-000000000001'$$,
  'coach loses access the moment a member is reassigned');
select throws_ok($$insert into public.feedback (coach_id, member_id, message) values (auth.uid(), 'b0000000-0000-0000-0000-000000000001', 'hi')$$,
  '42501', null, 'reassigned-away coach cannot give feedback');
select is_empty(format('select 1 from public.%I where %I = %L', t, c, 'b0000000-0000-0000-0000-000000000001'),
  'reassigned-away coach cannot read ' || t)
from (values ('profiles', 'id'), ('member_details', 'member_id'), ('body_measurements', 'member_id')) as v (t, c);
select throws_ok($$select public.send_template('d0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001')$$,
  '42501', null, 'reassigned-away coach cannot send workouts');
reset role;

-- Deactivated member 3 with a still-valid session
select set_config('request.jwt.claims', '{"sub":"b0000000-0000-0000-0000-000000000003","role":"authenticated"}', true);
set local role authenticated;
select is_empty($$select 1 from public.profiles$$, 'deactivated user reads no profiles');
select is_empty($$select 1 from public.memberships$$, 'deactivated user reads no memberships');
select throws_ok($$insert into public.body_measurements (member_id, weight_kg) values (auth.uid(), 60)$$,
  '42501', null, 'deactivated user cannot write');
select is_empty(format('select 1 from public.%I', t), 'deactivated user reads nothing from ' || t)
from unnest(array['gyms', 'member_details', 'coach_details', 'membership_status', 'workout_assignments',
                  'workout_logs', 'body_measurements', 'feedback', 'member_reports', 'notifications',
                  'device_tokens']) as t;
select throws_ok($$select public.register_device_token('tok-deactivated', 'android')$$,
  '42501', null, 'deactivated user cannot register a device');
select is_empty($$update storage.objects set metadata = '{}' where bucket_id = 'avatars' and name like 'b0000000-0000-0000-0000-000000000003/%' returning name$$,
  'deactivated user cannot change their avatar');
reset role;

-- Owner 2 (gym 2) against gym 1
select set_config('request.jwt.claims', '{"sub":"a0000000-0000-0000-0000-000000000002","role":"authenticated"}', true);
set local role authenticated;
select throws_ok($$select public.assign_coach('b0000000-0000-0000-0000-000000000001', null)$$,
  'P0002', null, 'owner of gym 2 cannot reassign a gym 1 member');
select throws_ok($$select public.deactivate_user('c0000000-0000-0000-0000-000000000001')$$,
  'P0002', null, 'owner of gym 2 cannot deactivate a gym 1 coach');
select is_empty($$select 1 from public.member_reports where gym_id = '10000000-0000-0000-0000-000000000001'$$,
  'owner of gym 2 cannot read gym 1 reports');
reset role;

-- ===========================================================================
-- Anonymous (logged-out) key
-- ===========================================================================
select set_config('request.jwt.claims', '{"role":"anon"}', true);
set local role anon;
select throws_ok(format('select 1 from public.%I', t), '42501', null, 'anon cannot read ' || t)
from unnest(array[
  'gyms', 'profiles', 'member_details', 'coach_details', 'memberships', 'membership_status',
  'workout_templates', 'template_exercises', 'workout_assignments', 'workout_logs',
  'body_measurements', 'feedback', 'member_reports', 'notifications', 'device_tokens'
]) as t;
select throws_ok(c, '42501', null, 'anon cannot call ' || split_part(c, '(', 1))
from unnest(array[
  $$select public.set_user_role('b0000000-0000-0000-0000-000000000001', 'coach')$$,
  $$select public.deactivate_user('b0000000-0000-0000-0000-000000000001')$$,
  $$select public.assign_coach('b0000000-0000-0000-0000-000000000001', null)$$,
  $$select public.add_membership('b0000000-0000-0000-0000-000000000001', 1)$$,
  $$select public.void_membership(gen_random_uuid(), 'x')$$,
  $$select public.send_template(gen_random_uuid(), 'b0000000-0000-0000-0000-000000000001')$$,
  $$select public.resolve_report(gen_random_uuid())$$,
  $$select public.register_device_token('t', 'web')$$
]) as c;
select is_empty($$select 1 from storage.objects where bucket_id = 'avatars'$$,
  'anon sees no avatars');
reset role;

select * from finish();
rollback;
