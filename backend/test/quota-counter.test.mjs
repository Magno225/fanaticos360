import test from "node:test";
import assert from "node:assert/strict";
import { Miniflare, convertV4MiniflareOptions } from "miniflare";
import { mkdtemp, rm } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
function createRuntime(persist = false) {
  return new Miniflare(convertV4MiniflareOptions({
    name: "fanaticos360-quota-test",
    modules: true,
    scriptPath: "dist/index.js",
    compatibilityDate: "2026-12-11",
    durableObjects: {
      QUOTA_COUNTER: {
        className: "QuotaCounter",
        useSQLite: true
      }
    },
    resourcePersistencePath: persist || undefined
  }));
}
async function getCounter(mf, name = "global") {
  const namespace = await mf.getDurableObjectNamespace(
    "QUOTA_COUNTER"
  );
  return namespace.get(namespace.idFromName(name));
}
function reserve(counter) {
  return counter.fetch("https://quota.internal/reserve", {
    method: "POST"
  });
}
test("Persistent counter initializes correctly", async () => {
  const mf = createRuntime();
  try {
    const counter = await getCounter(mf);
    const response = await reserve(counter);
    const data = await response.json();
    assert.equal(response.status, 200);
    assert.equal(data.allowed, true);
    assert.equal(data.state.used, 1);
    assert.equal(data.remaining, 89);
  } finally {
    await mf.dispose();
  }
});
test("Persistent counter increments correctly", async () => {
  const mf = createRuntime();
  try {
    const counter = await getCounter(mf);
    for (let i = 1; i <= 5; i++) {
      const response = await reserve(counter);
      const data = await response.json();
      assert.equal(response.status, 200);
      assert.equal(data.state.used, i);
      assert.equal(data.remaining, 90 - i);
    }
  } finally {
    await mf.dispose();
  }
});
test("Counter rejects invalid routes and methods", async () => {
  const mf = createRuntime();
  try {
    const counter = await getCounter(mf);
    const invalid = await counter.fetch(
      "https://quota.internal/unknown"
    );
    const method = await counter.fetch(
      "https://quota.internal/reserve"
    );
    assert.equal(invalid.status, 404);
    assert.equal(method.status, 405);
    assert.equal(method.headers.get("Allow"), "POST");
  } finally {
    await mf.dispose();
  }
});
test("Concurrent requests respect daily quota", async () => {
  const mf = createRuntime();
  try {
    const counter = await getCounter(mf);
    const results = await Promise.all(
      Array.from({ length: 120 }, async () => {
        const response = await reserve(counter);
        return { status: response.status, data: await response.json() };
      })
    );
    const accepted = results.filter(r => r.status === 200);
    const rejected = results.filter(r => r.status === 429);
    assert.equal(accepted.length, 90);
    assert.equal(rejected.length, 30);
    assert.equal(new Set(accepted.map(r => r.data.state.used)).size, 90);
  } finally {
    await mf.dispose();
  }
});
test("Global counter is shared between clients", async () => {
  const mf = createRuntime();
  try {
    const clientA = await getCounter(mf);
    const clientB = await getCounter(mf);
    const first = await (await reserve(clientA)).json();
    const second = await (await reserve(clientB)).json();
    assert.equal(first.state.used, 1);
    assert.equal(second.state.used, 2);
  } finally {
    await mf.dispose();
  }
});
test("Quota survives runtime restart", async () => {
  const directory = await mkdtemp(join(tmpdir(), "fanaticos-quota-"));
  let mf;
  try {
    mf = createRuntime(directory);
    const first = await getCounter(mf);
    const initial = await (await reserve(first)).json();
    assert.equal(initial.state.used, 1);
    await mf.dispose();
    mf = undefined;
    mf = createRuntime(directory);
    const second = await getCounter(mf);
    const result = await (await reserve(second)).json();
    assert.equal(result.state.used, 2);
  } finally {
    if (mf) await mf.dispose();
    await rm(directory, { recursive: true, force: true });
  }
});


