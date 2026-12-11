import test from "node:test";
import assert from "node:assert/strict";
import worker from "../src/index.ts";

test("Health endpoint returns HTTP 200", async () => {
  const request = new Request("http://localhost/health");
  const response = await worker.fetch(request);

  assert.equal(response.status, 200);
});

test("Health endpoint returns correct service information", async () => {
  const request = new Request("http://localhost/health");
  const response = await worker.fetch(request);
  const data = await response.json();

  assert.deepEqual(data, {
    status: "ok",
    service: "fanaticos360-backend",
    version: "0.1.0"
  });
});

test("Unknown endpoint returns HTTP 404", async () => {
  const request = new Request("http://localhost/unknown");
  const response = await worker.fetch(request);

  assert.equal(response.status, 404);
});

test("POST requests return HTTP 405", async () => {
  const request = new Request("http://localhost/health", {
    method: "POST"
  });

  const response = await worker.fetch(request);

  assert.equal(response.status, 405);
});

test("Responses use JSON content type", async () => {
  const request = new Request("http://localhost/health");
  const response = await worker.fetch(request);

  assert.equal(
    response.headers.get("Content-Type"),
    "application/json; charset=utf-8"
  );
});

test("Health responses are not cached", async () => {
  const request = new Request("http://localhost/health");
  const response = await worker.fetch(request);

  assert.equal(response.headers.get("Cache-Control"), "no-store");
});

test("Responses include nosniff security header", async () => {
  const request = new Request("http://localhost/health");
  const response = await worker.fetch(request);

  assert.equal(
    response.headers.get("X-Content-Type-Options"),
    "nosniff"
  );
});
