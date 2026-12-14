import Link from "next/link";

export default function NotFound() {
  return (
    <main className="flex flex-1 flex-col items-center justify-center gap-3 px-4 py-16 text-center">
      <h1>Page not found</h1>
      <p className="text-sm text-ink-2">It may have been removed, or it belongs to another gym.</p>
      <Link href="/" className="link font-medium">Back to the dashboard</Link>
    </main>
  );
}
