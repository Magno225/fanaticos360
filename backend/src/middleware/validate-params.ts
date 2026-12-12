import type { FootballEndpoint } from "../services/football-api.ts";

const ALLOWED_PARAMS: Record<FootballEndpoint, readonly string[]> = {
  "/fixtures": ["id", "date", "live", "league", "season"],
  "/fixtures/statistics": ["fixture"],
  "/fixtures/events": ["fixture"],
  "/fixtures/lineups": ["fixture"],
  "/fixtures/players": ["fixture"],
  "/leagues": ["id", "season"],
  "/standings": ["league", "season"]
};

export class ValidationError extends Error {
  readonly status = 400;

  constructor(message: string) {
    super(message);
    this.name = "ValidationError";
  }
}

function isPositiveInteger(value: string): boolean {
  return /^[1-9]\d*$/.test(value)
    && Number.isSafeInteger(Number(value));
}

function isValidDate(value: string): boolean {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) {
    return false;
  }

  const date = new Date(value + "T00:00:00Z");

  return !Number.isNaN(date.getTime())
    && date.toISOString().slice(0, 10) === value;
}

function isValidSeason(value: string): boolean {
  return /^\d{4}$/.test(value)
    && Number(value) >= 1900
    && Number(value) <= 2100;
}

function validateValue(key: string, value: string): void {
  let valid = false;

  switch (key) {
    case "id":
    case "fixture":
    case "league":
      valid = isPositiveInteger(value);
      break;

    case "season":
      valid = isValidSeason(value);
      break;

    case "date":
      valid = isValidDate(value);
      break;

    case "live":
      valid = value === "all";
      break;
  }

  if (!valid) {
    throw new ValidationError("Invalid parameter: " + key);
  }
}

function validateCombination(
  endpoint: FootballEndpoint,
  params: Record<string, string>
): void {
  const keys = Object.keys(params);

  if (endpoint === "/fixtures") {
    const signature = keys.sort().join(",");

    const allowed = [
      "id",
      "date",
      "live",
      "league,season",
      "date,league,season"
    ];

    if (!allowed.includes(signature)) {
      throw new ValidationError("Invalid fixtures parameters");
    }

    return;
  }

  if (endpoint === "/leagues") {
    if (!params.id) {
      throw new ValidationError("League id is required");
    }

    return;
  }

  if (endpoint === "/standings") {
    if (!params.league || !params.season) {
      throw new ValidationError("League and season are required");
    }

    return;
  }

  if (!params.fixture) {
    throw new ValidationError("Fixture id is required");
  }
}

export function validateParams(
  endpoint: FootballEndpoint,
  searchParams: URLSearchParams
): Record<string, string> {
  if (!Object.hasOwn(ALLOWED_PARAMS, endpoint)) {
    throw new ValidationError("Endpoint not allowed");
  }

  const allowed = ALLOWED_PARAMS[endpoint];
  const result: Record<string, string> = {};

  searchParams.forEach((value, key) => {
    if (!allowed.includes(key)) {
      throw new ValidationError("Unknown parameter");
    }

    if (Object.hasOwn(result, key)) {
      throw new ValidationError("Duplicate parameter: " + key);
    }

    validateValue(key, value);
    result[key] = value;
  });

  validateCombination(endpoint, result);

  return result;
}
