import test from "node:test";
import assert from "node:assert/strict";
import { FootballService } from "../src/services/football-service.ts";
import { FootballCache } from "../src/services/football-cache.ts";
import { reserveRequest } from "../src/services/quota-policy.ts";
function setup() {
  const entries = new Map();
  const calls = [];
  const cache = {
    async match(key) {
      return entries.get(key)?.clone();
    },
    async put(key, response) {
      entries.set(key, response.clone());
    }
  };
  const env = {
    API_FOOTBALL_KEY: "fake-test-key",
    QUOTA_COUNTER: {
      idFromName: name => name,
      get: () => ({
        async fetch() {
          calls.push("quota");
          return Response.json(reserveRequest(null));
        }
      })
    }
  };
  const service = new FootballService(
    env,
    async () => {
      calls.push("provider");
      return Response.json({ response: [{ id: 123 }] });
    },
    cache
  );
  return { service, calls, entries, cache };
}
test("Cache hit consumes no additional quota", async () => {
  const { service, calls } = setup();
  const params = new URLSearchParams("id=123");
  const first = await service.get("/fixtures", params);
  const second = await service.get("/fixtures", params);
  assert.deepEqual(first, second);
  assert.deepEqual(calls, ["quota", "provider"]);
});
test("Different queries use different cache entries", async () => {
  const { service, calls } = setup();
  await service.get("/fixtures", new URLSearchParams("id=123"));
  await service.get("/fixtures", new URLSearchParams("id=456"));
  assert.deepEqual(calls, [
    "quota", "provider", "quota", "provider"
  ]);
});
test("Parameter order does not change cache key", () => {
  const cache = new FootballCache();
  assert.equal(
    cache.key("/standings", { league: "39", season: "2024" }),
    cache.key("/standings", { season: "2024", league: "39" })
  );
});
test("Cache applies endpoint-specific TTL", () => {
  const cache = new FootballCache();
  assert.equal(cache.ttl("/fixtures", { live: "all" }), 120);
  assert.equal(cache.ttl("/leagues", {}), 86400);
  assert.equal(cache.ttl("/standings", {}), 3600);
});
test("Invalid requests never access provider", async () => {
  const { service, calls } = setup();
  await assert.rejects(
    () => service.get("/fixtures", new URLSearchParams("id=-1"))
  );
  assert.deepEqual(calls, []);
});
test("Cache read failure falls back to authorized request", async () => {
  const { service, calls, cache } = setup();
  cache.match = async () => {
    throw new Error("Cache unavailable");
  };
  await service.get("/fixtures", new URLSearchParams("id=123"));
  assert.deepEqual(calls, ["quota", "provider"]);
});
test("Cache write failure preserves valid provider response", async () => {
  const { service, cache } = setup();
  cache.put = async () => {
    throw new Error("Cache unavailable");
  };
  const data = await service.get(
    "/fixtures",
    new URLSearchParams("id=123")
  );
  assert.equal(data.response[0].id, 123);
});
