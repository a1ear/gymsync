import type { MembershipStatus } from "@/lib/format";

export type MembershipRow = {
  member_id: string | null;
  starts_on: string | null;
  ends_on: string | null;
  status: string | null;
};

export type CurrentMembership = { status: MembershipStatus | "none"; endsOn: string | null };

// A member's headline status from all their periods (the view already computed each
// period's status in the gym's timezone). Voided periods never count.
// Order of preference: the period covering today, then the next upcoming one,
// then the most recently ended one.
export function currentMembership(rows: MembershipRow[]): CurrentMembership {
  const live = rows.filter((r) => r.status && r.status !== "voided");
  const pick = (status: string[]) =>
    live
      .filter((r) => status.includes(r.status!))
      .sort((a, b) => (b.ends_on ?? "").localeCompare(a.ends_on ?? ""))[0];

  const current = pick(["active", "expiring"]);
  if (current) {
    // A renewal already queued after this period means the member is covered past this end date.
    const next = pick(["upcoming"]);
    return { status: current.status as MembershipStatus, endsOn: next?.ends_on ?? current.ends_on };
  }
  const upcoming = pick(["upcoming"]);
  if (upcoming) return { status: "upcoming", endsOn: upcoming.ends_on };
  const expired = pick(["expired"]);
  if (expired) return { status: "expired", endsOn: expired.ends_on };
  return { status: "none", endsOn: null };
}

export function groupByMember(rows: MembershipRow[]): Map<string, MembershipRow[]> {
  const map = new Map<string, MembershipRow[]>();
  for (const row of rows) {
    if (!row.member_id) continue;
    map.set(row.member_id, [...(map.get(row.member_id) ?? []), row]);
  }
  return map;
}
