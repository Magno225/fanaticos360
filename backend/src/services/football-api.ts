import type { Env } from "../config/environment.ts";

const BASE_URL = "https://v3.football.api-sports.io";

export type FootballEndpoint =
  | "/fixtures"
  | "/fixtures/statistics"
  | "/fixtures/events"
  | "/fixtures/lineups"
  | "/fixtures/players"
  | "/leagues"
  | "/standings";

const ALLOWED_ENDPOINTS = new Set<string>([
  "/fixtures",
  "/fixtures/statistics",
  "/fixtures/events",
  "/fixtures/lineups",
  "/fixtures/players",
  "/leagues",
  "/standings"
]);

export class FootballApiError extends Error {
  public readonly status: number;

  constructor(message: string, status: number) {
    super(message);
    this.name = "FootballApiError";
    this.status = status;
  }
}

export class FootballApiClient {
  private readonly env: Env;
  private readonly fetcher: typeof fetch;

  constructor(
    env: Env,
    fetcher: typeof fetch = fetch
  ) {
    this.env = env;
    this.fetcher = fetcher;
  }

  async get(
    endpoint: FootballEndpoint,
    params: Record<string, string> = {}
  ): Promise<unknown> {
    if (!ALLOWED_ENDPOINTS.has(endpoint)) {
      throw new FootballApiError(
        "Endpoint not allowed",
        400
      );
    }

    if (!this.env.API_FOOTBALL_KEY?.trim()) {
      throw new FootballApiError(
        "API credentials not configured",
        503
      );
    }

    const url = new URL(BASE_URL + endpoint);

    for (const [key, value] of Object.entries(params)) {
      url.searchParams.set(key, value);
    }

    let response: Response;

    try {
      response = await this.fetcher(url.toString(), {
        method: "GET",
        headers: {
          "x-apisports-key": this.env.API_FOOTBALL_KEY,
          "Accept": "application/json"
        },
        redirect: "error",
        signal: AbortSignal.timeout(10000)
      });
    } catch {
      throw new FootballApiError(
        "Football provider unavailable",
        502
      );
    }

    if (!response.ok) {
      throw new FootballApiError(
        "Football provider request failed",
        response.status
      );
    }

    let data: unknown;

    try {
      data = await response.json();
    } catch {
      throw new FootballApiError(
        "Invalid provider response",
        502
      );
    }

    if (
      typeof data !== "object" ||
      data === null ||
      !("response" in data) ||
      !Array.isArray(data.response)
    ) {
      throw new FootballApiError(
        "Invalid provider response",
        502
      );
    }

    if ("errors" in data && data.errors) {
      const errors = data.errors;

      if (
        typeof errors === "object" &&
        Object.keys(errors).length > 0
      ) {
        throw new FootballApiError(
          "Football provider returned errors",
          502
        );
      }
    }

    return data;
  }
}

