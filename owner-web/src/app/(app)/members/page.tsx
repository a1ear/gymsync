import Link from "next/link";
import type { Metadata } from "next";
import { requireOwner } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { currentMembership, groupByMember } from "@/lib/membership";
import { formatDate } from "@/lib/format";
import { StatusBadge } from "@/components/status-badge";

export const metadata: Metadata = { title: "Members" };

const filters = [
  { value: "", label: "All" },
  { value: "active", label: "Active" },
  { value: "expiring", label: "Expiring" },
  { value: "lapsed", label: "Expired / none" },
];

export default async function MembersPage({ searchParams }: PageProps<"/members">) {
  await requireOwner();
  const params = await searchParams;
  const q = typeof params.q === "string" ? params.q : "";
  const statusFilter = typeof params.status === "string" ? params.status : "";
  // Only letters, digits, spaces, _ and - reach the PostgREST filter string, so a
  // search cannot inject extra filter syntax (commas, parentheses, dots).
  const term = q.replace(/[^\p{L}\p{N} _-]/gu, "").trim().slice(0, 60);

  const supabase = await createClient();
  let query = supabase
    .from("profiles")
    .select("id, full_name, username, deactivated_at, member_details!member_details_member_id_fkey(coach:profiles!member_details_coach_id_fkey(full_name))")
    .eq("role", "member")
    .order("full_name");
  if (term) query = query.or(`full_name.ilike.%${term}%,username.ilike.%${term}%`);

  const [members, memberships] = await Promise.all([
    query,
    supabase.from("membership_status").select("member_id, starts_on, ends_on, status"),
  ]);
  if (members.error) throw new Error(members.error.message);
  if (memberships.error) throw new Error(memberships.error.message);

  const byMember = groupByMember(memberships.data);
  const rows = members.data
    .map((m) => ({ ...m, ...currentMembership(byMember.get(m.id) ?? []) }))
    .filter((m) => {
      if (statusFilter === "active") return m.status === "active" || m.status === "expiring";
      if (statusFilter === "expiring") return m.status === "expiring";
      if (statusFilter === "lapsed") return m.status === "expired" || m.status === "none";
      return true;
    });

  return (
    <div className="flex max-w-5xl flex-col gap-6">
      <h1>Members</h1>

      <form className="flex flex-wrap items-end gap-3" role="search">
        <label className="label">
          Search name or username
          <input name="q" defaultValue={q} className="field w-full sm:w-64" />
        </label>
        <label className="label">
          Membership
          <select name="status" defaultValue={statusFilter} className="field">
            {filters.map((f) => (
              <option key={f.value} value={f.value}>
                {f.label}
              </option>
            ))}
          </select>
        </label>
        <button className="btn btn-secondary">
          Apply
        </button>
      </form>

      {rows.length === 0 ? (
        <p className="card border border-dashed border-hairline px-4 py-10 text-center text-sm text-ink-2">
          {term || statusFilter ? "No members match." : "No members yet. Members join through the GymSync mobile app."}
        </p>
      ) : (
        <div className="overflow-x-auto card">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-black/5 bg-canvas text-ink-2">
              <tr>
                <th scope="col" className="px-4 py-3 font-medium">Name</th>
                <th scope="col" className="hidden px-4 py-3 font-medium sm:table-cell">Coach</th>
                <th scope="col" className="px-4 py-3 font-medium">Membership</th>
                <th scope="col" className="hidden px-4 py-3 font-medium sm:table-cell">Covered until</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-black/5">
              {rows.map((m) => (
                <tr key={m.id}>
                  <td className="px-4 py-3">
                    <Link href={`/members/${m.id}`} className="font-medium link text-ink">
                      {m.full_name}
                    </Link>
                    <span className="block text-ink-2">@{m.username}{m.deactivated_at && " · deactivated"}</span>
                  </td>
                  <td className="hidden px-4 py-3 text-ink-2 sm:table-cell">{m.member_details?.coach?.full_name ?? "—"}</td>
                  <td className="px-4 py-3">
                    <StatusBadge status={m.status} />
                    {m.endsOn && <span className="mt-1 block text-xs text-ink-2 sm:hidden">until {formatDate(m.endsOn)}</span>}
                  </td>
                  <td className="hidden px-4 py-3 text-ink-2 tabular-nums sm:table-cell">{m.endsOn ? formatDate(m.endsOn) : "—"}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
