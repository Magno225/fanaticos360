import test from "node:test";
import assert from "node:assert/strict";
import { createWorker } from "../src/index.ts";
import { reserveRequest } from "../src/services/quota-policy.ts";
function setup(quotaStatus = 200, providerStatus = 200) {
  const calls = [];
  const env = {
    API_FOOTBALL_KEY: "fake-test-key",
    FOOTBALL_ENABLED: "true",
    QUOTA_COUNTER: {
      idFromName(name) {
        return name;
      },
      get() {
        return {
          async fetch() {
            calls.push("quota");
            return Response.json(
              reserveRequest(null),
              { status: quotaStatus }
            );
          }
        };
      }
    }
  };
  const worker = createWorker(async () => {
    calls.push("provider");
    return Response.json(
      { response: [{ fixture: { id: 123 } }] },
      { status: providerStatus }
    );
  });
  function request(path) {
    return worker.fetch(
      new Request("https://test.local" + path),
      env
    );
  }
  return { env, calls, request };
}
test("Valid request reserves quota before provider call", async () => {
  const { request, calls } = setup();
  const response = await request("/api/football/fixtures?id=123");
  assert.equal(response.status, 200);
  assert.deepEqual(calls, ["quota", "provider"]);
  assert.equal((await response.json()).response[0].fixture.id, 123);
});
test("Invalid parameters consume no quota", async () => {
  const { request, calls } = setup();
  const response = await request("/api/football/fixtures?id=-1");
  assert.equal(response.status, 400);
  assert.deepEqual(calls, []);
});
test("Unknown routes consume no quota", async () => {
  const { request, calls } = setup();
  const response = await request("/api/football/unknown");
  assert.equal(response.status, 404);
  assert.deepEqual(calls, []);
});
test("Exhausted quota prevents provider calls", async () => {
  const { request, calls } = setup(429);
  const response = await request("/api/football/fixtures?id=123");
  assert.equal(response.status, 429);
  assert.deepEqual(calls, ["quota"]);
});
test("Unavailable quota prevents provider calls", async () => {
  const { request, calls } = setup(503);
  const response = await request("/api/football/fixtures?id=123");
  assert.equal(response.status, 503);
  assert.deepEqual(calls, ["quota"]);
});
test("Provider failure does not trigger retries", async () => {
  const { request, calls } = setup(200, 500);
  const response = await request("/api/football/fixtures?id=123");
  assert.equal(response.status, 502);
  assert.deepEqual(calls, ["quota", "provider"]);
});
test("Disabled football service consumes no quota", async () => {
  const { request, calls, env } = setup();
  delete env.FOOTBALL_ENABLED;
  const response = await request("/api/football/fixtures?id=123");
  assert.equal(response.status, 503);
  assert.deepEqual(calls, []);
});
test("Missing credentials consume no quota", async () => {
  const { request, calls, env } = setup();
  env.API_FOOTBALL_KEY = "";
  const response = await request("/api/football/fixtures?id=123");
  assert.equal(response.status, 503);
  assert.deepEqual(calls, []);
});
test("Invalid quota authorization prevents provider calls", async () => {
  const { request, calls, env } = setup();
  env.QUOTA_COUNTER.get = () => ({
    async fetch() {
      calls.push("quota");
      return Response.json({ allowed: false });
    }
  });
  const response = await request("/api/football/fixtures?id=123");
  assert.equal(response.status, 503);
  assert.deepEqual(calls, ["quota"]);
});
