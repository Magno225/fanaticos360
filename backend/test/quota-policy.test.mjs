import test from "node:test";
import assert from "node:assert/strict";
import { reserveRequest } from "../src/services/quota-policy.ts";
import {
  DAILY_REQUEST_LIMIT,
  getQuotaDay,
  getNextReset
} from "../src/config/quota.ts";
const now = new Date("2026-12-12T01:00:00Z");
const day = "2026-12-12";
test("Daily request limit is 90", () => {
  assert.equal(DAILY_REQUEST_LIMIT, 90);
});
test("Initial request starts quota counter", () => {
  const result = reserveRequest(null, now);
  assert.equal(result.allowed, true);
  assert.equal(result.state.used, 1);
  assert.equal(result.remaining, 89);
});
test("Existing quota counter increments", () => {
  const result = reserveRequest({ day, used: 20 }, now);
  assert.equal(result.allowed, true);
  assert.equal(result.state.used, 21);
  assert.equal(result.remaining, 69);
});
test("Allows the last available request", () => {
  const result = reserveRequest({ day, used: 89 }, now);
  assert.equal(result.allowed, true);
  assert.equal(result.state.used, 90);
  assert.equal(result.remaining, 0);
});
test("Rejects requests when quota is exhausted", () => {
  const result = reserveRequest({ day, used: 90 }, now);
  assert.equal(result.allowed, false);
  assert.equal(result.state.used, 90);
  assert.equal(result.remaining, 0);
});
test("Rejects requests above quota limit", () => {
  const result = reserveRequest({ day, used: 100 }, now);
  assert.equal(result.allowed, false);
  assert.equal(result.remaining, 0);
});
test("Quota resets on a new UTC day", () => {
  const result = reserveRequest({
    day: "2026-12-11",
    used: 90
  }, now);
  assert.equal(result.allowed, true);
  assert.equal(result.state.day, day);
  assert.equal(result.state.used, 1);
  assert.equal(result.remaining, 89);
});
test("Quota day uses UTC", () => {
  const date = new Date("2026-12-11T19:00:00-05:00");
  assert.equal(getQuotaDay(date), "2026-12-12");
});
test("Next reset occurs at UTC midnight", () => {
  assert.equal(
    getNextReset(now),
    "2026-12-13T00:00:00.000Z"
  );
});
test("Rejects negative quota counters", () => {
  assert.throws(
    () => reserveRequest({ day, used: -1 }, now),
    /Invalid quota state/
  );
});
test("Rejects fractional quota counters", () => {
  assert.throws(
    () => reserveRequest({ day, used: 1.5 }, now),
    /Invalid quota state/
  );
});
test("Rejects quota states from future days", () => {
  assert.throws(
    () => reserveRequest({
      day: "2026-12-14", used: 10
    }, now),
    /Invalid quota state/
  );
});
test("Never authorizes more than 90 daily requests", () => {
  let state = null;
  let accepted = 0;
  let rejected = 0;
  for (let i = 0; i < 120; i++) {
    const result = reserveRequest(state, now);
    state = result.state;
    if (result.allowed) {
      accepted++;
    } else {
      rejected++;
    }
  }
  assert.equal(accepted, 90);
  assert.equal(rejected, 30);
  assert.equal(state.used, 90);
});
