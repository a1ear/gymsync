import { formatDate } from "@/lib/format";
import { addDays } from "@/lib/dates";

// Plain SVG/HTML charts rendered on the server: no chart library, no client JS.

export function WeightChart({ points }: { points: { date: string; kg: number }[] }) {
  if (points.length < 2) {
    return <p className="text-sm text-ink-2">Needs at least two weigh-ins to draw a trend.</p>;
  }
  const w = 480;
  const h = 160;
  const pad = 24;
  const kgs = points.map((p) => p.kg);
  const min = Math.min(...kgs) - 1;
  const max = Math.max(...kgs) + 1;
  const x = (i: number) => pad + (i * (w - pad * 2)) / (points.length - 1);
  const y = (kg: number) => h - pad - ((kg - min) * (h - pad * 2)) / (max - min);
  const line = points.map((p, i) => `${x(i)},${y(p.kg)}`).join(" ");
  const first = points[0];
  const last = points[points.length - 1];
  const change = last.kg - first.kg;

  return (
    <figure>
      <svg viewBox={`0 0 ${w} ${h}`} className="h-40 w-full" role="img"
        aria-label={`Weight from ${first.kg} kg on ${formatDate(first.date)} to ${last.kg} kg on ${formatDate(last.date)}`}>
        <polyline points={line} fill="none" stroke="currentColor" strokeWidth="2" className="text-accent" />
        {points.map((p, i) => (
          <circle key={p.date} cx={x(i)} cy={y(p.kg)} r="3" className="fill-accent">
            <title>{`${formatDate(p.date)}: ${p.kg} kg`}</title>
          </circle>
        ))}
      </svg>
      <figcaption className="text-sm text-ink-2">
        {last.kg} kg now, {change === 0 ? "no change" : `${change > 0 ? "+" : ""}${change.toFixed(1)} kg`} since{" "}
        {formatDate(first.date)}
      </figcaption>
    </figure>
  );
}

export function WorkoutsPerWeek({ dates, today, weeks = 8 }: { dates: string[]; today: string; weeks?: number }) {
  const buckets = Array.from({ length: weeks }, (_, i) => {
    const end = addDays(today, -7 * (weeks - 1 - i));
    const start = addDays(end, -6);
    return { start, end, count: dates.filter((d) => d >= start && d <= end).length };
  });
  const max = Math.max(1, ...buckets.map((b) => b.count));

  return (
    <ol className="flex h-32 items-end gap-2" aria-label={`Workouts per week, last ${weeks} weeks`}>
      {buckets.map((b) => (
        <li key={b.end} className="flex flex-1 flex-col items-center gap-1">
          <span className="text-xs tabular-nums text-ink-2">{b.count}</span>
          <span className="w-full rounded-t bg-accent" style={{ height: `${(b.count / max) * 80 + 2}px` }} />
          <span className="sr-only">{`week ending ${formatDate(b.end)}`}</span>
        </li>
      ))}
    </ol>
  );
}
