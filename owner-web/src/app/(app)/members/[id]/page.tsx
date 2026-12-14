import Link from "next/link";
import { notFound } from "next/navigation";
import type { Metadata } from "next";
import { requireOwner } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { currentMembership } from "@/lib/membership";
import { addDays, gymToday } from "@/lib/dates";
import { formatCentavos, formatDate, type MembershipStatus } from "@/lib/format";
import { ActionForm } from "@/components/action-form";
import { StatusBadge } from "@/components/status-badge";
import { WeightChart, WorkoutsPerWeek } from "@/components/progress-charts";
import { addMembership, assignCoach, deactivateUser, setRole, voidMembership } from "../../actions";

export const metadata: Metadata = { title: "Member" };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export default async function MemberPage({ params }: PageProps<"/members/[id]">) {
  const owner = await requireOwner();
  const { id } = await params;
  if (!UUID.test(id)) notFound();

  const supabase = await createClient();
  const { data: member } = await supabase
    .from("profiles")
    .select("id, full_name, username, birthday, sex, created_at, deactivated_at, role, member_details!member_details_member_id_fkey(coach_id, height_m, goal)")
    .eq("id", id)
    .maybeSingle();
  // RLS returns nothing for people outside this gym, so they look like they do not exist.
  if (!member || member.role !== "member") notFound();

  const { data: gym } = await supabase
    .from("gyms")
    .select("timezone, monthly_fee_centavos")
    .eq("id", owner.gymId)
    .single();
  const today = gymToday(gym?.timezone ?? "Asia/Manila");

  const [memberships, coaches, weights, logs] = await Promise.all([
    supabase.from("membership_status").select("*").eq("member_id", id).order("starts_on", { ascending: false }),
    supabase.from("profiles").select("id, full_name").eq("role", "coach").is("deactivated_at", null).order("full_name"),
    supabase.from("body_measurements").select("measured_on, weight_kg").eq("member_id", id).order("measured_on"),
    supabase.from("workout_logs").select("performed_on").eq("member_id", id).gte("performed_on", addDays(today, -7 * 8 + 1)),
  ]);
  const error = memberships.error ?? coaches.error ?? weights.error ?? logs.error;
  if (error) throw new Error(error.message);
  const membershipRows = memberships.data ?? [];

  const current = currentMembership(membershipRows);
  const details = member.member_details;
  const active = !member.deactivated_at;
  const fee = gym?.monthly_fee_centavos ?? 0;

  return (
    <div className="flex max-w-5xl flex-col gap-6">
      <Link href="/members" className="link text-sm">
        ← All members
      </Link>

      <header className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <h1>{member.full_name}</h1>
          <p className="text-sm text-ink-2">
            @{member.username} · joined {formatDate(member.created_at)}
            {details?.height_m && ` · ${details.height_m} m`}
            {details?.goal && ` · goal: ${details.goal}`}
          </p>
        </div>
        <div className="flex items-center gap-2">
          {active ? <StatusBadge status={current.status} /> : <span className="rounded-full bg-black/5 px-2.5 py-1 text-xs font-medium text-ink-2">Deactivated</span>}
        </div>
      </header>

      <div className="grid gap-6 lg:grid-cols-2">
        <section aria-labelledby="progress-weight" className="card p-4">
          <h2 id="progress-weight" className="mb-3 font-semibold">Weight</h2>
          <WeightChart points={(weights.data ?? []).map((w) => ({ date: w.measured_on, kg: Number(w.weight_kg) }))} />
        </section>
        <section aria-labelledby="progress-workouts" className="card p-4">
          <h2 id="progress-workouts" className="mb-3 font-semibold">Workouts per week</h2>
          <WorkoutsPerWeek dates={(logs.data ?? []).map((l) => l.performed_on)} today={today} />
        </section>
      </div>

      <section aria-labelledby="memberships-heading" className="card">
        <div className="flex flex-wrap items-end justify-between gap-4 border-b border-black/5 p-4">
          <div>
            <h2 id="memberships-heading" className="font-semibold">Memberships</h2>
            <p className="text-sm text-ink-2">
              {formatCentavos(fee)} per month. The price is saved on each record, so later fee changes do not affect it.
            </p>
          </div>
          {active && (
            <ActionForm action={addMembership.bind(null, id)} submitLabel="Record payment" className="flex items-end gap-2">
              <label className="label">
                Months
                <select name="months" defaultValue="1" className="field">
                  {[1, 2, 3, 6, 12].map((n) => (
                    <option key={n} value={n}>
                      {n} ({formatCentavos(fee * n)})
                    </option>
                  ))}
                </select>
              </label>
            </ActionForm>
          )}
        </div>
        {membershipRows.length === 0 ? (
          <p className="px-4 py-6 text-sm text-ink-2">No memberships recorded yet.</p>
        ) : (
          <ul className="divide-y divide-black/5">
            {membershipRows.map((m) => (
              <li key={m.id} className="flex flex-wrap items-start justify-between gap-3 px-4 py-3 text-sm">
                <div>
                  <p className="font-medium tabular-nums">
                    {formatDate(m.starts_on!)} – {formatDate(m.ends_on!)} · {formatCentavos(m.fee_centavos!)}
                  </p>
                  {m.voided_at && <p className="text-ink-2">Voided: {m.void_reason}</p>}
                </div>
                <div className="flex items-start gap-3">
                  <StatusBadge status={m.status as MembershipStatus} />
                  {!m.voided_at && (
                    <details className="text-sm">
                      <summary className="link cursor-pointer text-[#b42318]">Void</summary>
                      <ActionForm
                        action={voidMembership.bind(null, id, m.id!)}
                        submitLabel="Void this record"
                        variant="danger"
                        confirmText="Void this membership? It stays on record as voided and cannot be undone."
                        className="mt-2 flex flex-col gap-2"
                      >
                        <label className="label">
                          Reason
                          <input name="reason" required maxLength={500} className="field" />
                        </label>
                      </ActionForm>
                    </details>
                  )}
                </div>
              </li>
            ))}
          </ul>
        )}
      </section>

      {active && (
        <section aria-labelledby="manage-heading" className="grid gap-4 card p-4 md:grid-cols-3">
          <h2 id="manage-heading" className="sr-only">Manage member</h2>
          <ActionForm action={assignCoach.bind(null, id)} submitLabel="Save coach" variant="secondary" className="flex flex-col items-start gap-2">
            <label className="label">
              Coach
              <select name="coach_id" defaultValue={details?.coach_id ?? ""} className="field">
                <option value="">No coach</option>
                {(coaches.data ?? []).map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.full_name}
                  </option>
                ))}
              </select>
            </label>
          </ActionForm>
          <ActionForm
            action={setRole.bind(null, id, "coach")}
            submitLabel="Make coach"
            variant="secondary"
            confirmText={`Make ${member.full_name} a coach? They lose their own coach and can build and send workouts.`}
            className="flex flex-col items-start gap-2"
          >
            <p className="text-sm text-ink-2">Promote to coach</p>
          </ActionForm>
          <ActionForm
            action={deactivateUser.bind(null, id)}
            submitLabel="Deactivate"
            variant="danger"
            confirmText={`Deactivate ${member.full_name}? They lose access to the app right away. Their records are kept.`}
            className="flex flex-col items-start gap-2"
          >
            <p className="text-sm text-ink-2">Remove access, keep records</p>
          </ActionForm>
        </section>
      )}
    </div>
  );
}
