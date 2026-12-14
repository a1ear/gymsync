import { statusStyles, type MembershipStatus } from "@/lib/format";

const labels: Record<MembershipStatus | "none", string> = {
  active: "Active",
  expiring: "Expiring",
  expired: "Expired",
  upcoming: "Upcoming",
  voided: "Voided",
  none: "No membership",
};

export function StatusBadge({ status }: { status: MembershipStatus | "none" }) {
  return (
    <span className={`inline-block rounded-full px-2.5 py-1 text-xs font-medium whitespace-nowrap ${statusStyles[status]}`}>
      {labels[status]}
    </span>
  );
}
