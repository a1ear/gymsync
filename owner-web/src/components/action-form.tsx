"use client";

import { useActionState, type ReactNode } from "react";

export type ActionState = { error?: string; ok?: string };
type Action = (state: ActionState, formData: FormData) => Promise<ActionState>;

const buttonStyles = {
  primary: "btn btn-primary",
  secondary: "btn btn-secondary",
  danger: "btn btn-danger",
};

// One form pattern for every owner action: server action, pending state,
// optional "are you sure", and the server's message shown in place.
export function ActionForm({
  action,
  children,
  submitLabel,
  confirmText,
  variant = "primary",
  className = "",
}: {
  action: Action;
  children?: ReactNode;
  submitLabel: string;
  confirmText?: string;
  variant?: keyof typeof buttonStyles;
  className?: string;
}) {
  const [state, formAction, pending] = useActionState(action, {});

  return (
    <form
      action={formAction}
      onSubmit={(event) => {
        if (confirmText && !window.confirm(confirmText)) event.preventDefault();
      }}
      className={className}
    >
      {children}
      <button
        type="submit"
        disabled={pending}
        className={buttonStyles[variant]}
      >
        {pending ? "Saving…" : submitLabel}
      </button>
      <p role="status" aria-live="polite" className="text-sm empty:hidden">
        {state.error && <span key={state.error} className="appear block text-[#b42318]">{state.error}</span>}
        {state.ok && <span key={state.ok} className="appear block text-[#1a7f37]">{state.ok}</span>}
      </p>
    </form>
  );
}

