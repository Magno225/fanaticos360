import test from "node:test";
import assert from "node:assert/strict";
import { QuotaCounter } from "../src/durable-objects/quota-counter.ts";
function createRequest() {
  return new Request("https://quota.internal/reserve", {
    method: "POST"
  });
}
test("Counter fails closed when storage is unavailable", async () => {
  const counter = new QuotaCounter({
    storage: {
      async transaction() {
        throw new Error("Storage unavailable");
      }
    }
  });
  const response = await counter.fetch(createRequest());
  const data = await response.json();
  assert.equal(response.status, 503);
  assert.equal(data.error, "Quota service unavailable");
});
test("Counter rejects requests when storage read fails", async () => {
  const counter = new QuotaCounter({
    storage: {
      async transaction(callback) {
        return callback({
          async get() {
            throw new Error("Read failure");
          },
          async put() {
            assert.fail("Storage must not be written");
          }
        });
      }
    }
  });
  const response = await counter.fetch(createRequest());
  assert.equal(response.status, 503);
});
test("Counter rejects requests when storage write fails", async () => {
  const counter = new QuotaCounter({
    storage: {
      async transaction(callback) {
        return callback({
          async get() {
            return undefined;
          },
          async put() {
            throw new Error("Write failure");
          }
        });
      }
    }
  });
  const response = await counter.fetch(createRequest());
  assert.equal(response.status, 503);
});
test("Counter does not expose internal storage errors", async () => {
  const counter = new QuotaCounter({
    storage: {
      async transaction() {
        throw new Error("INTERNAL_DATABASE_ERROR");
      }
    }
  });
  const response = await counter.fetch(createRequest());
  const body = await response.text();
  assert.equal(response.status, 503);
  assert.equal(body.includes("INTERNAL_DATABASE_ERROR"), false);
  assert.equal(JSON.parse(body).error, "Quota service unavailable");
});
test("Counter rejects corrupted quota state", async () => {
  let writes = 0;
  const counter = new QuotaCounter({
    storage: {
      async transaction(callback) {
        return callback({
          async get() {
            return {
              day: new Date().toISOString().slice(0, 10),
              used: -10
            };
          },
          async put() {
            writes++;
          }
        });
      }
    }
  });
  const response = await counter.fetch(createRequest());
  assert.equal(response.status, 503);
  assert.equal(writes, 0);
});
