import test from "node:test";
import assert from "node:assert/strict";
import {
  FootballApiClient,
  FootballApiError
} from "../src/services/football-api.ts";
const env = {
  API_FOOTBALL_KEY: "fake-test-key"
};
function mockResponse(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json"
    }
  });
}
test("Client returns valid provider data", async () => {
  const expected = {
    errors: [],
    response: [{ fixture: { id: 123 } }]
  };
  const client = new FootballApiClient(
    env,
    async () => mockResponse(expected)
  );
  const result = await client.get("/fixtures");
  assert.deepEqual(result, expected);
});
test("Client sends API key in request header", async () => {
  const client = new FootballApiClient(
    env,
    async (url, options) => {
      const headers = new Headers(options.headers);
      assert.equal(
        headers.get("x-apisports-key"),
        "fake-test-key"
      );
      assert.equal(options.method, "GET");
      return mockResponse({ errors: [], response: [] });
    }
  );
  await client.get("/fixtures");
});
test("Client builds correct request URL", async () => {
  const client = new FootballApiClient(
    env,
    async (url) => {
      const parsed = new URL(url);
      assert.equal(
        parsed.origin,
        "https://v3.football.api-sports.io"
      );
      assert.equal(parsed.pathname, "/fixtures");
      assert.equal(parsed.searchParams.get("league"), "39");
      assert.equal(parsed.searchParams.get("season"), "2024");
      return mockResponse({ errors: [], response: [] });
    }
  );
  await client.get("/fixtures", {
    league: "39",
    season: "2024"
  });
});
test("Client rejects unauthorized endpoints", async () => {
  const client = new FootballApiClient(env, async () => {
    assert.fail("Fetch should not be called");
  });
  await assert.rejects(
    client.get("/unauthorized"),
    { name: "FootballApiError", status: 400 }
  );
});
test("Client rejects missing API credentials", async () => {
  const client = new FootballApiClient(
    { API_FOOTBALL_KEY: "" },
    async () => {
      assert.fail("Fetch should not be called");
    }
  );
  await assert.rejects(
    client.get("/fixtures"),
    { name: "FootballApiError", status: 503 }
  );
});
test("Client handles provider HTTP errors", async () => {
  const client = new FootballApiClient(
    env,
    async () => mockResponse({}, 429)
  );
  await assert.rejects(
    client.get("/fixtures"),
    { name: "FootballApiError", status: 429 }
  );
});
test("Client handles network failures", async () => {
  const client = new FootballApiClient(
    env,
    async () => {
      throw new Error("Network unavailable");
    }
  );
  await assert.rejects(
    client.get("/fixtures"),
    { name: "FootballApiError", status: 502 }
  );
});
test("Client rejects invalid JSON", async () => {
  const client = new FootballApiClient(
    env,
    async () => new Response("Invalid JSON")
  );
  await assert.rejects(
    client.get("/fixtures"),
    { name: "FootballApiError", status: 502 }
  );
});
test("Client rejects invalid response structure", async () => {
  const client = new FootballApiClient(
    env,
    async () => mockResponse({ unexpected: true })
  );
  await assert.rejects(
    client.get("/fixtures"),
    { name: "FootballApiError", status: 502 }
  );
});
test("Client detects provider application errors", async () => {
  const client = new FootballApiClient(
    env,
    async () => mockResponse({
      errors: { requests: "Daily limit reached" },
      response: []
    })
  );
  await assert.rejects(
    client.get("/fixtures"),
    { name: "FootballApiError", status: 502 }
  );
});
test("Client prevents HTTP redirects", async () => {
  const client = new FootballApiClient(
    env,
    async (url, options) => {
      assert.equal(options.redirect, "error");
      return mockResponse({
        errors: [],
        response: []
      });
    }
  );
  await client.get("/fixtures");
});
test("Client does not expose credentials in errors", async () => {
  const client = new FootballApiClient(
    env,
    async () => {
      throw new Error("Sensitive value: fake-test-key");
    }
  );
  await assert.rejects(
    client.get("/fixtures"),
    (error) => {
      assert.ok(error instanceof FootballApiError);
      assert.equal(error.message.includes("fake-test-key"), false);
      return true;
    }
  );
});
