import Link from "next/link";
import type { Metadata } from "next";
import { requireOwner } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { ActionForm } from "@/components/action-form";
import { deactivateUser, setRole } from "../actions";

export const metadata: Metadata = { title: "Coaches" };

export default async function CoachesPage() {
  await requireOwner();
  const supabase = await createClient();

  const [coaches, assignments] = await Promise.all([
    supabase
      .from("profiles")
      .select("id, full_name, username, coach_details(specialty)")
      .eq("role", "coach")
      .is("deactivated_at", null)
      .order("full_name"),
    supabase.from("member_details").select("coach_id").not("coach_id", "is", null),
  ]);
  if (coaches.error) throw new Error(coaches.error.message);
  if (assignments.error) throw new Error(assignments.error.message);

  const memberCount = (coachId: string) => assignments.data.filter((a) => a.coach_id === coachId).length;

  return (
    <div className="flex max-w-5xl flex-col gap-6">
      <header>
        <h1>Coaches</h1>
        <p className="text-sm text-ink-2">
          To add a coach, open a member&apos;s page and choose <strong>Make coach</strong>. Coaches cannot sign themselves up.
        </p>
      </header>

      {coaches.data.length === 0 ? (
        <p className="card border border-dashed border-hairline px-4 py-10 text-center text-sm text-ink-2">
          No coaches yet. <Link href="/members" className="link">Promote a member</Link> to get started.
        </p>
      ) : (
        <ul className="grid gap-3 md:grid-cols-2">
          {coaches.data.map((c) => (
            <li key={c.id} className="flex flex-col gap-3 card p-4">
              <div>
                <p className="font-semibold">{c.full_name}</p>
                <p className="text-sm text-ink-2">
                  @{c.username}
                  {c.coach_details?.specialty && ` · ${c.coach_details.specialty}`}
                </p>
                <p className="mt-1 text-sm">
                  {memberCount(c.id)} assigned member{memberCount(c.id) === 1 ? "" : "s"}
                </p>
              </div>
              <div className="flex flex-wrap gap-3">
                <ActionForm
                  action={setRole.bind(null, c.id, "member")}
                  submitLabel="Make member"
                  variant="secondary"
                  confirmText={`Make ${c.full_name} a member again? Their members will have no coach until you reassign them.`}
                />
                <ActionForm
                  action={deactivateUser.bind(null, c.id)}
                  submitLabel="Deactivate"
                  variant="danger"
                  confirmText={`Deactivate ${c.full_name}? They lose access right away and their members become unassigned.`}
                />
              </div>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
