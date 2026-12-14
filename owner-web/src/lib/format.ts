// Money is stored as integer centavos; it is only turned into pesos for display.
const peso = new Intl.NumberFormat("en-PH", { style: "currency", currency: "PHP" });
export const formatCentavos = (centavos: number) => peso.format(centavos / 100);

const calendarDay = new Intl.DateTimeFormat("en-PH", { dateStyle: "medium", timeZone: "UTC" });
// shortcut: timestamps display in Manila time (the default gym timezone); pass the gym's timezone when a second gym is real
const instantDay = new Intl.DateTimeFormat("en-PH", { dateStyle: "medium", timeZone: "Asia/Manila" });

// `date` columns (YYYY-MM-DD) are plain calendar days; `timestamptz` values are instants.
export const formatDate = (value: string) =>
  value.length === 10
    ? calendarDay.format(new Date(`${value}T00:00:00Z`))
    : instantDay.format(new Date(value));

export type MembershipStatus = "active" | "expiring" | "expired" | "upcoming" | "voided";

export const statusStyles: Record<MembershipStatus | "none", string> = {
  active: "bg-emerald-100 text-emerald-800",
  expiring: "bg-amber-100 text-amber-900",
  expired: "bg-rose-100 text-rose-800",
  upcoming: "bg-sky-100 text-sky-800",
  voided: "bg-zinc-200 text-zinc-700 line-through",
  none: "bg-zinc-100 text-zinc-600",
};
