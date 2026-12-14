# GymSync Owner (web)

The gym owner's dashboard for GymSync: memberships and payments, coaches, member
progress, member reports and gym settings. Members and coaches use the Flutter
mobile app; both talk to the same Supabase backend in `../supabase`.

Stack: Next.js 16 (App Router, server actions), Tailwind CSS 4, Supabase (`@supabase/ssr`).

## Run locally

From the repo root (needs Docker running):

```bash
npx supabase start        # local Postgres + Auth, applies migrations and seed
```

Then in `owner-web/`:

```bash
cp .env.example .env.local   # paste the publishable key printed by `supabase start`
npm install
npm run dev                  # http://localhost:3000
```

Demo owner: `owner1@gymsync.test` / `gymsync-demo` (local seed data only).
Member and coach accounts are refused here on purpose.

## Checks

```bash
npm test          # unit tests (membership status logic)
npm run lint
npm run build
npx supabase test db   # from the repo root: 136 database attack tests
```

## How access is enforced

- `src/proxy.ts` sends signed-out visitors to `/login`.
- `src/lib/auth.ts` (`requireOwner`) re-checks the owner role on every page and action.
- The database is the real fence: row level security and owner-only database
  functions (`add_membership`, `void_membership`, `assign_coach`, ...) re-check the
  role and gym, so a leaked key or a hand-written request gets nothing extra.

## Rules the UI follows

- Money is stored as integer centavos. Each membership saves the price it was sold
  at; changing the gym fee never changes past records.
- Memberships are never edited or deleted. Mistakes are voided with a reason.
- Dates ("today", expiry) use the gym's timezone (Asia/Manila by default).
