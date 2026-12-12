import test from "node:test";
import assert from "node:assert/strict";
import {
  QuotaService,
  QuotaServiceError
} from "../src/services/quota-service.ts";
import {
  reserveRequest
} from "../src/services/quota-policy.ts";
function validDecision() {
  return reserveRequest(null);
}
function createService(handler) {
  const calls = [];
  const namespace = {
    idFromName(name) {
      calls.push({ name });
      return name;
    },
    get(id) {
      calls.push({ id });
      return {
        async fetch(url, options) {
          calls.push({
            url,
            method: options.method
          });
          return handler();
        }
      };
    }
  };
  return {
    service: new QuotaService(namespace),
    calls
  };
}
test("Quota service accepts valid reservations", async () => {
  const decision = validDecision();
  const { service } = createService(
    () => Response.json(decision)
  );
  const result = await service.reserve();
  assert.equal(result.allowed, true);
  assert.equal(result.state.used, 1);
  assert.equal(result.remaining, 89);
  assert.equal(result.limit, 90);
});
test("Quota service uses the global counter", async () => {
  const { service, calls } = createService(
    () => Response.json(validDecision())
  );
  await service.reserve();
  assert.deepEqual(calls, [
    { name: "global" },
    { id: "global" },
    {
      url: "https://quota.internal/reserve",
      method: "POST"
    }
  ]);
});
test("Quota service rejects exhausted quota", async () => {
  const { service } = createService(
    () => Response.json(
      { allowed: false },
      { status: 429 }
    )
  );
  await assert.rejects(
    () => service.reserve(),
    error =>
      error instanceof QuotaServiceError &&
      error.status === 429
  );
});
test("Quota service rejects unavailable counter", async () => {
  const { service } = createService(
    () => new Response(null, { status: 503 })
  );
  await assert.rejects(
    () => service.reserve(),
    error =>
      error instanceof QuotaServiceError &&
      error.status === 503
  );
});
test("Quota service handles communication failures safely", async () => {
  const { service } = createService(() => {
    throw new Error("INTERNAL_CONNECTION_ERROR");
  });
  await assert.rejects(
    () => service.reserve(),
    error =>
      error instanceof QuotaServiceError &&
      error.status === 503 &&
      error.message === "Quota service unavailable" &&
      !error.message.includes("INTERNAL_CONNECTION_ERROR")
  );
});
test("Quota service rejects invalid JSON", async () => {
  const { service } = createService(
    () => new Response("invalid-json", { status: 200 })
  );
  await assert.rejects(
    () => service.reserve(),
    error =>
      error instanceof QuotaServiceError &&
      error.status === 503
  );
});
test("Quota service rejects false authorization", async () => {
  const decision = {
    ...validDecision(),
    allowed: false
  };
  const { service } = createService(
    () => Response.json(decision)
  );
  await assert.rejects(
    () => service.reserve(),
    error =>
      error instanceof QuotaServiceError &&
      error.status === 503
  );
});
test("Quota service rejects counters outside quota limit", async () => {
  const decision = validDecision();
  decision.state.used = 91;
  decision.remaining = 0;
  const { service } = createService(
    () => Response.json(decision)
  );
  await assert.rejects(
    () => service.reserve(),
    error =>
      error instanceof QuotaServiceError &&
      error.status === 503
  );
});
test("Quota service rejects inconsistent decisions", async () => {
  const invalidDecisions = [
    null,
    {},
    { ...validDecision(), limit: 100 },
    { ...validDecision(), remaining: 500 },
    { ...validDecision(), resetAt: "invalid-date" },
    { ...validDecision(), state: null }
  ];
  for (const decision of invalidDecisions) {
    const { service } = createService(
      () => Response.json(decision)
    );
    await assert.rejects(
      () => service.reserve(),
      error =>
        error instanceof QuotaServiceError &&
        error.status === 503
    );
  }
});
