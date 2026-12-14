# GymSync v2 — Supabase schema and RLS plan (DRAFT, not approved)

Status: approved 2026-12-12 (all five section-6 defaults). Built 2026-12-14 in `supabase/`; 136 pgTAP tests pass locally.

Changes made after the security review (2026-12-14):
- Dates use the gym's timezone (`gyms.timezone`, default `Asia/Manila`), not UTC.
- `workout_assignments.coach_id` and `feedback.coach_id` are `on delete restrict`: deleting a coach must not erase members' history. Coaches are deactivated, not deleted.
- Deactivating a member also unassigns their coach.
- Read policies use set-returning helpers (`private.coach_member_ids()`, `private.owner_gym_user_ids()`) so they can use indexes.
- Known limits: open sign-up (anyone can join as a member: needs rate limiting before launch), account deletion needs an anonymize path (App Store rule), months drift at month-end.
Source: capstone ERD and data dictionary (Appendix C) and the v1 Flutter code in `lib/`.
Scope: one gym (as in the capstone). `gym_id` is kept on rows so a second gym is a data change, not a rewrite.

## 1. What changes from v1

| v1 (PHP + MySQL) | v2 (Supabase) | Why |
|---|---|---|
| 4 user tables (`member`, `coach`, `admin`, `gym_manager`), each with its own `password` column | One `profiles` table keyed to `auth.users`, with a `role` column. Supabase Auth owns passwords | One login system, no password columns, and roles can change without moving rows |
| `admin` role (developers, full access) | Dropped as an app role. Developers use the Supabase dashboard / service key | An "all access" app role is the account an attacker wants |
| `member.status` + `member.expiry` overwritten on renewal | `memberships` table, one row per paid period, with the fee snapshotted | Never rewrite history: past periods and the price paid stay on record |
| `gym_monthly_fee varchar` | `monthly_fee_centavos integer` | Money is an exact integer, never text or float |
| One "template" row = one exercise sent to one member | `workout_templates` + `template_exercises` (reusable, many exercises) and `workout_assignments` (a copy sent to a member) | A coach builds a template once and sends it to many members. Editing it later does not change what was already sent |
| `user_progress.workouts_per_day` typed in by the member | `workout_logs` (one row per finished workout) + `body_measurements` (weight) | Workout counts are derived from real logs instead of a number the user types |
| `member_id` passed in the request body and trusted | `auth.uid()` on the server, checked by RLS | Never trust the client: v1 let anyone send any `member_id` |
| `is_deleted` flags | `deactivated_at timestamptz` on profiles | Same idea, and it also records when |

## 2. Tables

All ids are `uuid` (`gen_random_uuid()`), all times are `timestamptz default now()`. Every foreign key gets an index.

**gyms**
- `id`, `name not null`, `address`, `contact_number`, `operating_hours`
- `monthly_fee_centavos integer not null check (monthly_fee_centavos >= 0)`
- `created_at`

**profiles** (one per auth user, created by a trigger on `auth.users` insert)
- `id uuid pk references auth.users on delete cascade`
- `gym_id not null references gyms`
- `role app_role not null default 'member'`, where `app_role` = `member | coach | owner`
- `username text not null unique check (username ~ '^[a-z0-9_]{3,30}$')`
- `full_name not null`, `birthday date`, `sex text check (sex in ('male','female','other'))`
- `avatar_path text` (path in the `avatars` storage bucket)
- `deactivated_at`, `created_at`

**member_details** (1:1 with a member profile)
- `member_id uuid pk references profiles on delete cascade`
- `coach_id uuid references profiles` (null = no coach yet)
- `height_m numeric(4,2) check (height_m between 0.5 and 2.8)`
- `goal text`

**coach_details** (1:1 with a coach profile)
- `coach_id uuid pk references profiles on delete cascade`, `specialty text`

**memberships** (one row per paid period, never edited after insert)
- `id`, `member_id not null`, `gym_id not null`
- `starts_on date not null`, `ends_on date not null check (ends_on > starts_on)`
- `fee_centavos integer not null` (snapshot of the gym fee at the time)
- `created_by not null` (the owner who recorded it), `voided_at`, `void_reason`
- Status (active / expiring / expired) is computed in a view from the dates, not stored

**workout_templates** (owned by a coach)
- `id`, `coach_id not null`, `name not null`, `notes`, `times_per_week smallint check (times_per_week between 1 and 7)`, `created_at`, `updated_at`

**template_exercises**
- `id`, `template_id not null references workout_templates on delete cascade`
- `position smallint not null`, `name not null`
- `sets smallint check (sets between 1 and 20)`, `reps smallint check (reps between 1 and 200)`, `notes`
- `unique (template_id, position)`

**workout_assignments** (a template sent to one member, frozen at send time)
- `id`, `template_id references workout_templates on delete set null`
- `coach_id not null`, `member_id not null`
- `snapshot jsonb not null` (name, times per week, exercises at the moment of sending)
- `status assignment_status not null default 'pending'`, where the enum is `pending | accepted | rejected`
- `sent_at`, `responded_at`

**workout_logs** (a member finished a workout)
- `id`, `member_id not null`, `assignment_id references workout_assignments` (null = free workout)
- `performed_on date not null default current_date`, `notes`, `created_at`

**body_measurements**
- `id`, `member_id not null`, `measured_on date not null`
- `weight_kg numeric(5,2) not null check (weight_kg between 20 and 400)`
- `unique (member_id, measured_on)`

**feedback** (coach to member)
- `id`, `coach_id not null`, `member_id not null`, `workout_log_id references workout_logs`
- `message text not null check (length(message) between 1 and 2000)`, `created_at`

**member_reports** (member to owner, for example a complaint about a coach)
- `id`, `member_id not null`, `gym_id not null`
- `report_type` = `coach | facility | app | other`, `description not null`
- `status` = `pending | resolved`, `resolved_by`, `resolved_at`, `created_at`

**notifications** (in-app list; push goes out through FCM)
- `id`, `user_id not null`, `kind text not null`, `title`, `body`, `link jsonb`, `read_at`, `created_at`
- Rows are written only by triggers and RPCs, never directly by clients

**device_tokens** (FCM)
- `user_id`, `token text not null unique`, `platform`, `updated_at`

**Storage:** an `avatars` bucket. A user may write only to `avatars/{their uid}/...`.

## 3. Who can do what (the role matrix)

R = read, W = insert/update/delete, `rpc` = only through a server function, — = no access.

| Table | Member | Coach | Owner |
|---|---|---|---|
| gyms | R own gym | R own gym | R, W own gym |
| profiles | R self + own coach; W own safe columns | R self + assigned members; W own safe columns | R whole gym; role and deactivate via `rpc` |
| member_details | R, W own (not `coach_id`) | R assigned members | R gym; assign coach via `rpc` |
| coach_details | R own coach | R, W own | R gym |
| memberships | R own | — | R gym; add and void via `rpc` |
| workout_templates + exercises | — | R, W own | — |
| workout_assignments | R own; accept/reject own pending | R own sent; send via `rpc` | R gym |
| workout_logs | R, W own | R assigned members | R gym |
| body_measurements | R, W own | R assigned members | R gym |
| feedback | R own | R, insert for assigned members | R gym |
| member_reports | R, insert own | — | R gym; resolve |
| notifications | R own; mark read | R own; mark read | R own; mark read |
| device_tokens | W own | W own | W own |

"Assigned members" means `member_details.coach_id = auth.uid()`. When the owner moves a member to another coach, the old coach loses access at once.

## 4. How the rules are enforced

1. **RLS on every table in `public`**, with no exceptions. A table without policies returns nothing.
2. **Helper functions** live in a `private` schema, which is not exposed to the API. They are `security definer`, `stable`, with `set search_path = ''`:
   ```sql
   private.my_role()  returns app_role  -- role of auth.uid(), null if deactivated
   private.my_gym()   returns uuid
   private.is_my_member(member uuid) returns boolean  -- caller is that member's coach
   ```
   Policies call them as `(select private.my_role())`, so Postgres evaluates them once per query, not once per row.
3. **Nobody can promote themselves.** Signups always get `role = 'member'`; the trigger ignores any role sent in sign-up metadata. Clients have column-level `update` grants only on safe columns:
   ```sql
   revoke update on public.profiles from authenticated;
   grant update (full_name, birthday, sex, avatar_path) on public.profiles to authenticated;
   revoke update on public.member_details from authenticated;
   grant update (height_m, goal) on public.member_details to authenticated;
   ```
4. **Anything that crosses a role boundary or snapshots a value is an RPC.** Each one re-checks the caller's role and gym:
   - `set_user_role(user, role)` and `deactivate_user(user)`: owner only, same gym
   - `assign_coach(member, coach)`: owner only; the target must be an active coach in the same gym
   - `add_membership(member, months)`: owner only; copies the current gym fee into `fee_centavos`
   - `void_membership(id, reason)`: owner only; sets `voided_at` and never deletes
   - `send_template(template, member)`: coach only; the member must be theirs; copies the exercises into `snapshot`
5. **Accept/reject is a narrow update.** The member may update `status` only, only on their own `pending` rows, and only to `accepted` or `rejected` (enforced by the policy `using` + `with check` and a column grant).
6. **Notifications come from triggers** on `workout_assignments` (sent and answered), `workout_logs` (finished) and `feedback` (given). An Edge Function then sends the FCM push.
7. **History is protected.** `memberships`, `feedback` and `workout_assignments.snapshot` have no update policy for clients. Corrections are voids.

## 5. Tests that must pass before this is called done

Run against a local Supabase (`supabase test db`, pgTAP), signed in as seeded users. Each line is a test:

- Member A cannot read member B's logs, measurements, feedback, memberships or assignments
- Member cannot set their own `role` to `coach` or `owner`, by update or in sign-up metadata
- Member cannot change their own `coach_id`
- Member cannot accept another member's assignment, or re-answer one already answered
- Member cannot insert a membership or a notification
- Coach cannot read a member who is not assigned to them, including right after being reassigned away
- Coach cannot send a template to another coach's member
- Coach cannot read or edit another coach's templates
- Owner of gym 1 cannot read anything in gym 2 (seed a second gym to prove it)
- Deactivated user gets nothing back, even with a valid session
- Changing the gym fee does not change `fee_centavos` on existing memberships
- Editing a template does not change an already-sent assignment's `snapshot`
- Anon (logged-out) key reads zero rows from every table
- User cannot upload into another user's `avatars/` folder

## 6. Open decisions (need your answer)

1. **Coach sign-up.** v1 had a public coach registration page, so anyone could call themselves a coach. Plan: everyone signs up as a member and the owner promotes them to coach on the web app. OK?
2. **Admin role.** Dropped (developers use the dashboard). OK, or do you want an in-app admin?
3. **Multiple exercises per template.** v1 had one exercise per template. The plan moves to many. OK?
4. **Workout logging.** v1 asked for weight and a "number of workouts" when finishing. The plan logs each workout and counts them, and weight is a separate entry. OK?
5. **Login with username.** Supabase Auth logs in with email. The plan keeps `username` for display only and logs in with email + password. OK, or do you need username login?
