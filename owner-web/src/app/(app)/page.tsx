import Link from "next/link";
import type { Metadata } from "next";
import { requireOwner } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { currentMembership, groupByMember } from "@/lib/membership";
import { addDays, gymToday } from "@/lib/dates";
import { formatDate } from "@/lib/format";
import { StatusBadge } from "@/components/status-badge";

export const metadata: Metadata = { title: "Dashboard" };

export default async function DashboardPage() {
  const owner = await requireOwner();
  const supabase = await createClient();

  const { data: gym } = await supabase.from("gyms").select("timezone").eq("id", owner.gymId).single();
  const timezone = gym?.timezone ?? "Asia/Manila";
  const today = gymToday(timezone);
  const weekAgo = addDays(today, -6);

  // RLS limits every query below to this owner's gym.
  const [members, memberships, logs, reports] = await Promise.all([
    supabase.from("profiles").select("id, full_name, created_at").eq("role", "member").is("deactivated_at", null),
    supabase.from("membership_status").select("member_id, starts_on, ends_on, status"),
    supabase.from("workout_logs").select("id", { count: "exact", head: true }).gte("performed_on", weekAgo),
    supabase.from("member_reports").select("id", { count: "exact", head: true }).eq("status", "pending"),
  ]);

  const error = members.error ?? memberships.error ?? logs.error ?? reports.error;
  if (error) throw new Error(error.message);

  const byMember = groupByMember(memberships.data ?? []);
  const rows = (members.data ?? []).map((m) => ({ ...m, ...currentMembership(byMember.get(m.id) ?? []) }));
  const count = (status: string) => rows.filter((r) => r.status === status).length;
  const expiring = rows
    .filter((r) => r.status === "expiring")
    .sort((a, b) => (a.endsOn ?? "").localeCompare(b.endsOn ?? ""));
  const monthAgo = addDays(today, -29);
  const joinedOn = (ts: string) => new Date(ts).toLocaleDateString("en-CA", { timeZone: timezone });
  const newMembers = rows.filter((r) => joinedOn(r.created_at) >= monthAgo).length;

  const stats = [
    { label: "Active members", value: count("active") + count("expiring"), href: "/members" },
    { label: "Expiring within 7 days", value: count("expiring"), href: "/members?status=expiring" },
    { label: "Expired or no membership", value: count("expired") + count("none"), href: "/members?status=lapsed" },
    { label: "Workouts logged this week", value: logs.count ?? 0 },
    { label: "New members (30 days)", value: newMembers },
    { label: "Open reports", value: reports.count ?? 0, href: "/reports" },
  ];

  return (
    <div className="flex max-w-5xl flex-col gap-8">
      <header>
        <h1>Dashboard</h1>
        <p className="text-sm text-ink-2">Today is {formatDate(today)} at your gym.</p>
      </header>

      <section aria-label="Summary" className="grid grid-cols-2 gap-3 lg:grid-cols-3">
        {stats.map((stat) => {
          const body = (
            <>
              <p className="text-3xl font-semibold tabular-nums">{stat.value}</p>
              <p className="mt-1 text-sm text-ink-2">{stat.label}</p>
            </>
          );
          const box = "card p-4";
          return stat.href ? (
            <Link key={stat.label} href={stat.href} className={`${box} pressable`}>
              {body}
            </Link>
          ) : (
            <div key={stat.label} className={box}>
              {body}
            </div>
          );
        })}
      </section>

      <section aria-labelledby="expiring-heading" className="card">
        <h2 id="expiring-heading" className="border-b border-black/5 px-4 py-3 font-semibold">
          Renewals due soon
        </h2>
        {expiring.length === 0 ? (
          <p className="px-4 py-6 text-sm text-ink-2">No memberships end in the next 7 days.</p>
        ) : (
          <ul className="divide-y divide-black/5">
            {expiring.map((m) => (
              <li key={m.id} className="flex items-center justify-between gap-4 px-4 py-3">
                <Link href={`/members/${m.id}`} className="font-medium link text-ink">
                  {m.full_name}
                </Link>
                <span className="flex items-center gap-3 text-sm text-ink-2">
                  ends {m.endsOn && formatDate(m.endsOn)} <StatusBadge status={m.status} />
                </span>
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  );
}
