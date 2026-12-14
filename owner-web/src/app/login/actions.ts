"use server";

import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import type { ActionState } from "@/components/action-form";

export async function signIn(_state: ActionState, formData: FormData): Promise<ActionState> {
  const email = String(formData.get("email") ?? "").trim();
  const password = String(formData.get("password") ?? "");
  if (!email || !password) return { error: "Enter your email and password." };

  const supabase = await createClient();
  const { data, error } = await supabase.auth.signInWithPassword({ email, password });
  // Same message for unknown email and wrong password, so accounts cannot be probed.
  if (error || !data.user) return { error: "Wrong email or password." };

  const { data: profile } = await supabase
    .from("profiles")
    .select("role, deactivated_at")
    .eq("id", data.user.id)
    .maybeSingle();

  if (profile?.role !== "owner" || profile.deactivated_at) {
    await supabase.auth.signOut();
    return { error: "This site is for gym owners. Members and coaches use the GymSync mobile app." };
  }

  redirect("/");
}

export async function signOut() {
  const supabase = await createClient();
  await supabase.auth.signOut();
  redirect("/login");
}
