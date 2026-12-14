import { requireOwner } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { signOut } from "@/app/login/actions";
import { NavLinks } from "@/components/nav-links";

export default async function AppLayout({ children }: LayoutProps<"/">) {
  const owner = await requireOwner();
  const supabase = await createClient();
  const { data: gym } = await supabase.from("gyms").select("name").eq("id", owner.gymId).maybeSingle();

  return (
    <div className="flex flex-1 flex-col md:flex-row">
      {/* Translucent chrome: sticky on top for phones, a full-height sidebar on desktop. */}
      <aside className="material sticky top-0 z-10 border-b border-black/5 md:h-dvh md:w-64 md:shrink-0 md:border-r md:border-b-0">
        <div className="flex h-full flex-col">
          <div className="px-5 pt-5 pb-3">
            <p className="eyebrow">GymSync</p>
            <p className="truncate text-[1.0625rem] font-semibold tracking-[-0.012em]">{gym?.name ?? "Your gym"}</p>
          </div>
          <NavLinks />
          <div className="mt-auto hidden border-t border-black/5 px-5 py-4 md:block">
            <p className="truncate text-sm font-medium">{owner.fullName}</p>
            <p className="text-xs text-ink-2">Owner</p>
            <form action={signOut} className="mt-2">
              <button className="link text-sm font-medium">Sign out</button>
            </form>
          </div>
        </div>
      </aside>
      <main className="flex-1 px-4 py-6 md:px-10 md:py-10">{children}</main>
      <form action={signOut} className="border-t border-black/5 px-4 py-4 md:hidden">
        <button className="link text-sm font-medium">Sign out ({owner.fullName})</button>
      </form>
    </div>
  );
}
