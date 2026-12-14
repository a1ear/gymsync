import Link from "next/link";
import type { Metadata } from "next";
import { requireOwner } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { formatDate } from "@/lib/format";
import { ActionForm } from "@/components/action-form";
import { resolveReport } from "../actions";

export const metadata: Metadata = { title: "Reports" };

const typeLabels: Record<string, string> = { coach: "Coach", facility: "Facility", app: "App", other: "Other" };

export default async function ReportsPage() {
  await requireOwner();
  const supabase = await createClient();
  const { data: reports, error } = await supabase
    .from("member_reports")
    .select("id, report_type, description, status, created_at, resolved_at, member:profiles!member_reports_member_id_fkey(id, full_name)")
    .order("status") // pending first (enum order)
    .order("created_at", { ascending: false });
  if (error) throw new Error(error.message);

  return (
    <div className="flex max-w-3xl flex-col gap-6">
      <h1>Member reports</h1>
      {reports.length === 0 ? (
        <p className="card border border-dashed border-hairline px-4 py-10 text-center text-sm text-ink-2">
          No reports. Members can send one from the mobile app.
        </p>
      ) : (
        <ul className="flex flex-col gap-3">
          {reports.map((r) => (
            <li key={r.id} className="card p-4">
              <div className="flex flex-wrap items-center justify-between gap-2 text-sm">
                <span className="font-medium">
                  {typeLabels[r.report_type]} ·{" "}
                  {r.member ? (
                    <Link href={`/members/${r.member.id}`} className="link text-ink">
                      {r.member.full_name}
                    </Link>
                  ) : (
                    "Unknown member"
                  )}
                </span>
                <span className="text-ink-2">{formatDate(r.created_at)}</span>
              </div>
              <p className="mt-2 whitespace-pre-wrap text-sm">{r.description}</p>
              {r.status === "pending" ? (
                <ActionForm action={resolveReport.bind(null, r.id)} submitLabel="Mark resolved" variant="secondary" className="mt-3 flex items-center gap-3" />
              ) : (
                <p className="mt-3 text-sm text-accent">Resolved {r.resolved_at && formatDate(r.resolved_at)}</p>
              )}
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
