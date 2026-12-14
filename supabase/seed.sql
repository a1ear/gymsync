-- GymSync demo data. FAKE people only. Loaded by `supabase db reset`.
-- Every demo account's password is: gymsync-demo  (public demo value, not a secret)
--
-- LOCAL ONLY. Never run this against a hosted project (no `db push --include-seed`,
-- no seeding on preview branches): it creates owner logins with a published password.
--
-- Gym 1 "Iron Haven Fitness": owner1, coach1, coach2, member1 (coach1), member2 (coach2), member3 (no coach)
-- Gym 2 "Northside Strength":  owner2, coach3, member4 (coach3), with data in every table,
--                              so tests can prove gym 1 cannot see any of it
-- The pgTAP tests in tests/database rely on these fixed ids.

insert into public.gyms (id, name, address, contact_number, operating_hours, monthly_fee_centavos, created_at)
values
  ('10000000-0000-0000-0000-000000000001', 'Iron Haven Fitness', '123 Example St, Bacolod City',
   '+63 900 000 0001', '6:00 AM - 10:00 PM', 150000, '2026-01-01T00:00:00Z'),
  ('10000000-0000-0000-0000-000000000002', 'Northside Strength', '456 Sample Ave, Bacolod City',
   '+63 900 000 0002', '7:00 AM - 9:00 PM', 120000, '2026-01-02T00:00:00Z');

-- Creating auth users fires on_auth_user_created, which makes each a member of gym 1.
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change
)
select
  '00000000-0000-0000-0000-000000000000', u.id, 'authenticated', 'authenticated', u.email,
  extensions.crypt('gymsync-demo', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}',
  jsonb_build_object('username', u.username, 'full_name', u.full_name),
  now(), now(), '', '', '', ''
from (values
  ('a0000000-0000-0000-0000-000000000001'::uuid, 'owner1@gymsync.test',  'owner_iris',  'Iris Santos'),
  ('c0000000-0000-0000-0000-000000000001'::uuid, 'coach1@gymsync.test',  'coach_marco', 'Marco Reyes'),
  ('c0000000-0000-0000-0000-000000000002'::uuid, 'coach2@gymsync.test',  'coach_lena',  'Lena Cruz'),
  ('b0000000-0000-0000-0000-000000000001'::uuid, 'member1@gymsync.test', 'member_ana',  'Ana Lim'),
  ('b0000000-0000-0000-0000-000000000002'::uuid, 'member2@gymsync.test', 'member_ben',  'Ben Tan'),
  ('b0000000-0000-0000-0000-000000000003'::uuid, 'member3@gymsync.test', 'member_cara', 'Cara Dela Paz'),
  ('a0000000-0000-0000-0000-000000000002'::uuid, 'owner2@gymsync.test',  'owner_noel',  'Noel Garcia'),
  ('c0000000-0000-0000-0000-000000000003'::uuid, 'coach3@gymsync.test',  'coach_paolo', 'Paolo Villa'),
  ('b0000000-0000-0000-0000-000000000004'::uuid, 'member4@gymsync.test', 'member_dino', 'Dino Ramos')
) as u (id, email, username, full_name);

insert into auth.identities (id, user_id, provider_id, provider, identity_data, last_sign_in_at, created_at, updated_at)
select gen_random_uuid(), u.id, u.id::text, 'email',
       jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
       now(), now(), now()
from auth.users u
where u.email like '%@gymsync.test';

-- Roles and gyms (the seed runs as the database owner, so it bypasses RLS).
update public.profiles set role = 'owner'
where id in ('a0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000002');
update public.profiles set role = 'coach'
where id in ('c0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000002',
             'c0000000-0000-0000-0000-000000000003');
update public.profiles set gym_id = '10000000-0000-0000-0000-000000000002'
where id in ('a0000000-0000-0000-0000-000000000002', 'b0000000-0000-0000-0000-000000000004',
             'c0000000-0000-0000-0000-000000000003');

-- Only members keep a member_details row.
delete from public.member_details
where member_id in (select id from public.profiles where role <> 'member');

insert into public.coach_details (coach_id, specialty) values
  ('c0000000-0000-0000-0000-000000000001', 'Strength and conditioning'),
  ('c0000000-0000-0000-0000-000000000002', 'Weight loss'),
  ('c0000000-0000-0000-0000-000000000003', 'Powerlifting');

update public.member_details set coach_id = 'c0000000-0000-0000-0000-000000000001', height_m = 1.62, goal = 'Build strength'
where member_id = 'b0000000-0000-0000-0000-000000000001';
update public.member_details set coach_id = 'c0000000-0000-0000-0000-000000000002', height_m = 1.75, goal = 'Lose 5 kg'
where member_id = 'b0000000-0000-0000-0000-000000000002';
update public.member_details set height_m = 1.58, goal = 'Stay active'
where member_id = 'b0000000-0000-0000-0000-000000000003';
update public.member_details set coach_id = 'c0000000-0000-0000-0000-000000000003', height_m = 1.80, goal = 'Bigger deadlift'
where member_id = 'b0000000-0000-0000-0000-000000000004';

insert into public.memberships (member_id, gym_id, starts_on, ends_on, fee_centavos, created_by) values
  ('b0000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001',
   current_date - 20, current_date + 10, 150000, 'a0000000-0000-0000-0000-000000000001'),
  ('b0000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000001',
   current_date - 40, current_date - 10, 150000, 'a0000000-0000-0000-0000-000000000001'),
  ('b0000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000002',
   current_date - 5, current_date + 25, 120000, 'a0000000-0000-0000-0000-000000000002');

-- coach1's template, sent to member1 twice (one accepted, one pending)
insert into public.workout_templates (id, coach_id, name, notes, times_per_week) values
  ('d0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000001',
   'Upper Body A', 'Rest 90 seconds between sets', 2),
  ('d0000000-0000-0000-0000-000000000002', 'c0000000-0000-0000-0000-000000000002',
   'Fat Burn Circuit', 'Keep moving between stations', 3),
  ('d0000000-0000-0000-0000-000000000003', 'c0000000-0000-0000-0000-000000000003',
   'Deadlift Day', null, 1);

insert into public.template_exercises (template_id, position, name, sets, reps) values
  ('d0000000-0000-0000-0000-000000000001', 1, 'Bench Press', 4, 8),
  ('d0000000-0000-0000-0000-000000000001', 2, 'Bent-over Row', 4, 10),
  ('d0000000-0000-0000-0000-000000000001', 3, 'Overhead Press', 3, 10),
  ('d0000000-0000-0000-0000-000000000002', 1, 'Jumping Jacks', 3, 30),
  ('d0000000-0000-0000-0000-000000000002', 2, 'Kettlebell Swing', 3, 15),
  ('d0000000-0000-0000-0000-000000000003', 1, 'Deadlift', 5, 5);

insert into public.workout_assignments (id, template_id, coach_id, member_id, snapshot, status, responded_at)
select a.id, t.id, t.coach_id, a.member_id,
  jsonb_build_object(
    'name', t.name, 'notes', t.notes, 'times_per_week', t.times_per_week,
    'exercises', (select jsonb_agg(jsonb_build_object('position', e.position, 'name', e.name,
                    'sets', e.sets, 'reps', e.reps, 'notes', e.notes) order by e.position)
                  from public.template_exercises e where e.template_id = t.id)),
  a.status::public.assignment_status,
  case when a.status = 'pending' then null else now() end
from (values
  ('e0000000-0000-0000-0000-000000000001'::uuid, 'd0000000-0000-0000-0000-000000000001'::uuid,
   'b0000000-0000-0000-0000-000000000001'::uuid, 'accepted'),
  ('e0000000-0000-0000-0000-000000000002'::uuid, 'd0000000-0000-0000-0000-000000000001'::uuid,
   'b0000000-0000-0000-0000-000000000001'::uuid, 'pending'),
  ('e0000000-0000-0000-0000-000000000003'::uuid, 'd0000000-0000-0000-0000-000000000002'::uuid,
   'b0000000-0000-0000-0000-000000000002'::uuid, 'pending'),
  ('e0000000-0000-0000-0000-000000000004'::uuid, 'd0000000-0000-0000-0000-000000000003'::uuid,
   'b0000000-0000-0000-0000-000000000004'::uuid, 'accepted')
) as a (id, template_id, member_id, status)
join public.workout_templates t on t.id = a.template_id;

-- Two weeks of history for the charts
insert into public.workout_logs (member_id, assignment_id, performed_on)
select 'b0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001', current_date - d
from generate_series(1, 14, 3) as d;
insert into public.workout_logs (member_id, performed_on)
select 'b0000000-0000-0000-0000-000000000002', current_date - d
from generate_series(2, 14, 4) as d;
insert into public.workout_logs (member_id, assignment_id, performed_on) values
  ('b0000000-0000-0000-0000-000000000004', 'e0000000-0000-0000-0000-000000000004', current_date - 1);

insert into public.body_measurements (member_id, measured_on, weight_kg)
select 'b0000000-0000-0000-0000-000000000001', current_date - d, 58.0 + d * 0.1
from generate_series(0, 14, 7) as d;
insert into public.body_measurements (member_id, measured_on, weight_kg)
select 'b0000000-0000-0000-0000-000000000002', current_date - d, 82.0 + d * 0.2
from generate_series(0, 14, 7) as d;
insert into public.body_measurements (member_id, measured_on, weight_kg) values
  ('b0000000-0000-0000-0000-000000000004', current_date, 90.0);

insert into public.feedback (coach_id, member_id, message) values
  ('c0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 'Great form on the bench this week.'),
  ('c0000000-0000-0000-0000-000000000002', 'b0000000-0000-0000-0000-000000000002', 'Try to add one more circuit round.'),
  ('c0000000-0000-0000-0000-000000000003', 'b0000000-0000-0000-0000-000000000004', 'Keep your back flat.');

insert into public.member_reports (member_id, gym_id, report_type, description) values
  ('b0000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000001', 'facility', 'Treadmill 3 is broken.'),
  ('b0000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000002', 'facility', 'Chalk bin is empty.');
