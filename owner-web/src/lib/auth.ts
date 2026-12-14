import "server-only";
import { cache } from "react";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export type Owner = { id: string; fullName: string; gymId: string };

// The data access gate for every owner page and action. Hiding links is not
// security: this re-checks the role on the server, and the database checks it again.
export const requireOwner = cache(async (): Promise<Owner> => {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) redirect("/login");

  const { data: profile } = await supabase
    .from("profiles")
    .select("id, full_name, gym_id, role, deactivated_at")
    .eq("id", user.id)
    .maybeSingle();

  if (!profile || profile.role !== "owner" || profile.deactivated_at) {
    redirect("/login?error=not-owner");
  }

  return { id: profile.id, fullName: profile.full_name, gymId: profile.gym_id };
});
