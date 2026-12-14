// Run: npm test   (node's built-in test runner, no extra dependency)
import { test } from "node:test";
import assert from "node:assert/strict";
import { currentMembership, type MembershipRow } from "./membership.ts";

const row = (status: string, ends_on: string): MembershipRow => ({
  member_id: "m",
  starts_on: "2026-01-01",
  ends_on,
  status,
});

test("no periods means no membership", () => {
  assert.deepEqual(currentMembership([]), { status: "none", endsOn: null });
});

test("voided periods are ignored", () => {
  assert.deepEqual(currentMembership([row("voided", "2026-12-31")]), { status: "none", endsOn: null });
});

test("an active period wins over expired ones", () => {
  const result = currentMembership([row("expired", "2026-10-01"), row("active", "2026-12-31")]);
  assert.deepEqual(result, { status: "active", endsOn: "2026-12-31" });
});

test("a queued renewal extends the covered-until date", () => {
  const result = currentMembership([row("expiring", "2026-12-20"), row("upcoming", "2027-01-20")]);
  assert.deepEqual(result, { status: "expiring", endsOn: "2027-01-20" });
});

test("latest expired period is reported when nothing is current", () => {
  const result = currentMembership([row("expired", "2026-05-01"), row("expired", "2026-09-01")]);
  assert.deepEqual(result, { status: "expired", endsOn: "2026-09-01" });
});
