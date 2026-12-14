import type { Metadata } from "next";
import { ActionForm } from "@/components/action-form";
import { signIn } from "./actions";

export const metadata: Metadata = { title: "Sign in" };

export default async function LoginPage({ searchParams }: PageProps<"/login">) {
  const { error } = await searchParams;

  return (
    <main className="relative isolate flex flex-1 items-center justify-center px-4 py-16">
      <div className="login-backdrop -z-10" aria-hidden="true">
        <span />
        <span />
        <span />
        <span />
        <span />
      </div>
      <div className="card material w-full max-w-sm p-8">
        <p className="eyebrow">GymSync</p>
        <h1 className="mt-1">Owner sign in</h1>
        <p className="mt-2 text-sm text-ink-2">Manage memberships, coaches and reports for your gym.</p>

        {error === "not-owner" && (
          <p className="mt-4 rounded-xl bg-amber-50 p-3 text-sm text-amber-900">
            That account is not an active gym owner.
          </p>
        )}

        <ActionForm action={signIn} submitLabel="Sign in" className="mt-6 flex flex-col gap-4">
          <label className="label">
            Email
            <input name="email" type="email" autoComplete="email" required className="field" />
          </label>
          <label className="label">
            Password
            <input name="password" type="password" autoComplete="current-password" required className="field" />
          </label>
        </ActionForm>
      </div>
    </main>
  );
}
