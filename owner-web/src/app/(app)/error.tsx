"use client";

export default function AppError({ error, reset }: { error: Error & { digest?: string }; reset: () => void }) {
  return (
    <div role="alert" className="card max-w-lg p-6">
      <h1 className="text-xl">Something went wrong loading this page.</h1>
      <p className="mt-2 text-sm text-ink-2">
        Check your connection and try again.{error.digest && ` (ref ${error.digest})`}
      </p>
      <button onClick={reset} className="btn btn-primary mt-4">
        Try again
      </button>
    </div>
  );
}
