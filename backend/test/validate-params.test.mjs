import test from "node:test";
import assert from "node:assert/strict";
import {
  validateParams,
  ValidationError
} from "../src/middleware/validate-params.ts";

function validate(endpoint, query) {
  return validateParams(
    endpoint,
    new URLSearchParams(query)
  );
}

test("Accepts valid fixture queries", () => {
  const queries = [
    "id=1653411",
    "date=2026-12-11",
    "live=all",
    "league=39&season=2024",
    "date=2024-12-11&league=39&season=2024"
  ];

  for (const query of queries) {
    assert.deepEqual(
      validate("/fixtures", query),
      Object.fromEntries(new URLSearchParams(query))
    );
  }
});

test("Accepts valid fixture detail queries", () => {
  const endpoints = [
    "/fixtures/statistics",
    "/fixtures/events",
    "/fixtures/lineups",
    "/fixtures/players"
  ];

  for (const endpoint of endpoints) {
    assert.deepEqual(
      validate(endpoint, "fixture=1653411"),
      { fixture: "1653411" }
    );
  }
});

test("Accepts valid league queries", () => {
  assert.deepEqual(
    validate("/leagues", "id=39"),
    { id: "39" }
  );

  assert.deepEqual(
    validate("/leagues", "id=39&season=2024"),
    { id: "39", season: "2024" }
  );
});

test("Accepts valid standings queries", () => {
  assert.deepEqual(
    validate("/standings", "league=39&season=2024"),
    { league: "39", season: "2024" }
  );
});

test("Rejects unknown parameters", () => {
  assert.throws(
    () => validate("/fixtures", "apikey=123"),
    ValidationError
  );
});

test("Rejects duplicate parameters", () => {
  assert.throws(
    () => validate("/fixtures", "id=123&id=456"),
    ValidationError
  );
});

test("Rejects invalid identifiers", () => {
  const values = [
    "0", "-5", "abc", "1.5",
    "01", "9007199254740992"
  ];

  for (const value of values) {
    assert.throws(
      () => validate("/fixtures", "id=" + value),
      ValidationError
    );
  }
});

test("Rejects invalid dates", () => {
  const dates = [
    "2026-02-30",
    "2026-13-01",
    "2025-02-29",
    "11-12-2026",
    "invalid"
  ];

  for (const date of dates) {
    assert.throws(
      () => validate("/fixtures", "date=" + date),
      ValidationError
    );
  }
});

test("Accepts valid leap year dates", () => {
  assert.deepEqual(
    validate("/fixtures", "date=2024-02-29"),
    { date: "2024-02-29" }
  );
});

test("Rejects invalid seasons", () => {
  for (const season of ["abc", "24", "1800", "2200"]) {
    assert.throws(
      () => validate("/standings", "league=39&season=" + season),
      ValidationError
    );
  }
});

test("Rejects invalid live values", () => {
  assert.throws(
    () => validate("/fixtures", "live=true"),
    ValidationError
  );
});

test("Rejects invalid parameter combinations", () => {
  const queries = [
    "",
    "league=39",
    "season=2024",
    "id=123&live=all",
    "date=2026-12-11&live=all"
  ];

  for (const query of queries) {
    assert.throws(
      () => validate("/fixtures", query),
      ValidationError
    );
  }
});

test("Rejects missing required parameters", () => {
  for (const endpoint of [
    "/fixtures/statistics",
    "/fixtures/events",
    "/fixtures/lineups",
    "/fixtures/players",
    "/leagues",
    "/standings"
  ]) {
    assert.throws(
      () => validate(endpoint, ""),
      ValidationError
    );
  }
});

test("Rejects unauthorized endpoints", () => {
  assert.throws(
    () => validate("/unauthorized", "id=123"),
    ValidationError
  );
});

test("Rejects prototype property parameters", () => {
  assert.throws(
    () => validate("/fixtures", "__proto__=123"),
    ValidationError
  );
});

test("Validation errors return status 400", () => {
  assert.throws(
    () => validate("/fixtures", "id=-1"),
    { name: "ValidationError", status: 400 }
  );
});
