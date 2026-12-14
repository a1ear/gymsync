"use server";

// Owner mutations. Each one re-checks the owner on the server (requireOwner) and
// then calls a database function that checks the role and gym again. Validation
// here is for friendly messages; the database constraints are the real fence.

import { revalidatePath } from "next/cache";
import { requireOwner } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import type { ActionState } from "@/components/action-form";

const field = (formData: FormData, name: string) => String(formData.get(name) ?? "").trim();

function done(error: { message: string } | null, ok: string, ...paths: string[]): ActionState {
  if (error) return { error: error.message };
  paths.forEach((path) => revalidatePath(path));
  return { ok };
}

export async function addMembership(memberId: string, _s: ActionState, formData: FormData): Promise<ActionState> {
  await requireOwner();
  const months = Number(field(formData, "months"));
  if (!Number.isInteger(months) || months < 1 || months > 24) return { error: "Choose 1 to 24 months." };

  const supabase = await createClient();
  const { error } = await supabase.rpc("add_membership", { p_member: memberId, p_months: months });
  return done(error, `Recorded ${months} month${months === 1 ? "" : "s"}.`, `/members/${memberId}`, "/members", "/");
}

export async function voidMembership(
  memberId: string,
  membershipId: string,
  _s: ActionState,
  formData: FormData,
): Promise<ActionState> {
  await requireOwner();
  const reason = field(formData, "reason");
  if (!reason) return { error: "Give a reason for voiding." };
  if (reason.length > 500) return { error: "Keep the reason under 500 characters." };

  const supabase = await createClient();
  const { error } = await supabase.rpc("void_membership", { p_membership: membershipId, p_reason: reason });
  return done(error, "Voided.", `/members/${memberId}`, "/members", "/");
}

export async function assignCoach(memberId: string, _s: ActionState, formData: FormData): Promise<ActionState> {
  await requireOwner();
  const coachId = field(formData, "coach_id");

  const supabase = await createClient();
  const { error } = await supabase.rpc("assign_coach", {
    p_member: memberId,
    // empty choice = unassign; the function accepts null
    p_coach: (coachId || null) as string,
  });
  return done(error, coachId ? "Coach assigned." : "Coach removed.", `/members/${memberId}`, "/members", "/coaches");
}

export async function setRole(userId: string, role: "member" | "coach"): Promise<ActionState> {
  await requireOwner();
  const supabase = await createClient();
  const { error } = await supabase.rpc("set_user_role", { p_user: userId, p_role: role });
  return done(
    error,
    role === "coach" ? "Now a coach." : "Now a member.",
    `/members/${userId}`,
    "/members",
    "/coaches",
  );
}

export async function deactivateUser(userId: string): Promise<ActionState> {
  await requireOwner();
  const supabase = await createClient();
  const { error } = await supabase.rpc("deactivate_user", { p_user: userId });
  return done(error, "Deactivated.", `/members/${userId}`, "/members", "/coaches", "/");
}

export async function resolveReport(reportId: string): Promise<ActionState> {
  await requireOwner();
  const supabase = await createClient();
  const { error } = await supabase.rpc("resolve_report", { p_report: reportId });
  return done(error, "Resolved.", "/reports", "/");
}

// Pesos typed as text ("1500" or "1500.50") become integer centavos without
// passing through a float.
function pesosToCentavos(text: string): number | null {
  const match = /^(\d{1,7})(?:\.(\d{1,2}))?$/.exec(text.replace(/,/g, ""));
  if (!match) return null;
  return Number(match[1]) * 100 + Number((match[2] ?? "0").padEnd(2, "0"));
}

export async function updateGym(_s: ActionState, formData: FormData): Promise<ActionState> {
  const owner = await requireOwner();
  const name = field(formData, "name");
  const fee = pesosToCentavos(field(formData, "monthly_fee"));
  if (!name || name.length > 200) return { error: "Gym name is required (up to 200 characters)." };
  if (fee === null) return { error: "Enter the monthly fee in pesos, for example 1500 or 1500.50." };

  const supabase = await createClient();
  const { error } = await supabase
    .from("gyms")
    .update({
      name,
      address: field(formData, "address") || null,
      contact_number: field(formData, "contact_number") || null,
      operating_hours: field(formData, "operating_hours") || null,
      monthly_fee_centavos: fee,
    })
    .eq("id", owner.gymId);
  return done(error, "Gym details saved. Existing memberships keep the price they were sold at.", "/settings", "/");
}
