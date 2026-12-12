import type { FootballEndpoint } from "./football-api.ts";
export class FootballCache {
  private readonly cache?: Cache;
  constructor(cache?: Cache) {
    this.cache = cache;
  }
  key(
    endpoint: FootballEndpoint,
    params: Record<string, string>
  ): string {
    const url = new URL(
      "https://fanaticos360-backend.alejocc-magno2005.workers.dev/cache/v1" + endpoint
    );
    for (const key of Object.keys(params).sort()) {
      url.searchParams.set(key, params[key]);
    }
    return url.toString();
  }
  ttl(
    endpoint: FootballEndpoint,
    params: Record<string, string>
  ): number {
    switch (endpoint) {
      case "/fixtures":
        return params.live || params.id ? 120 : 900;
      case "/fixtures/statistics":
        return 300;
      case "/fixtures/events":
        return 120;
      case "/fixtures/lineups":
        return 1800;
      case "/fixtures/players":
        return 300;
      case "/leagues":
        return 86400;
      case "/standings":
        return 3600;
    }
  }
  async get(key: string): Promise<unknown | undefined> {
    try {
      const response = await this.cache?.match(key);
      if (!response || !response.ok) {
        return undefined;
      }
      const data = await response.json();
      if (
        typeof data !== "object" ||
        data === null ||
        !("response" in data) ||
        !Array.isArray(data.response)
      ) {
        return undefined;
      }
      return data;
    } catch {
      return undefined;
    }
  }
  async put(
    key: string,
    data: unknown,
    ttl: number
  ): Promise<void> {
    try {
      await this.cache?.put(
        key,
        new Response(JSON.stringify(data), {
          headers: {
            "Content-Type": "application/json",
            "Cache-Control": "public, max-age=" + ttl
          }
        })
      );
    } catch {
      // Cache failure must not invalidate provider data.
    }
  }
}
