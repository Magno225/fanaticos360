import type { Env } from "./config/environment.ts";
import { resolveFootballRoute } from "./config/football-routes.ts";
import { FootballService } from "./services/football-service.ts";
import { FootballApiError } from "./services/football-api.ts";
import { QuotaServiceError } from "./services/quota-service.ts";
import { ValidationError } from "./middleware/validate-params.ts";
export { QuotaCounter } from "./durable-objects/quota-counter.ts";
function jsonResponse(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store",
      "X-Content-Type-Options": "nosniff"
    }
  });
}
export function createWorker(fetcher: typeof fetch = fetch) {
  return {
    async fetch(request: Request, env?: Env): Promise<Response> {
      const url = new URL(request.url);
      if (request.method !== "GET") {
        return jsonResponse({ error: "Method not allowed" }, 405);
      }
      if (url.pathname === "/health") {
        return jsonResponse({
          status: "ok",
          service: "fanaticos360-backend",
          version: "0.1.0"
        });
      }
      const endpoint = resolveFootballRoute(url.pathname);
      if (!endpoint) {
        return jsonResponse({ error: "Endpoint not found" }, 404);
      }
      if (
        !env ||
        env.FOOTBALL_ENABLED !== "true" ||
        !env.API_FOOTBALL_KEY?.trim() ||
        !env.QUOTA_COUNTER
      ) {
        return jsonResponse({ error: "Football service unavailable" }, 503);
      }
      try {
        const service = new FootballService(env, fetcher, typeof caches !== "undefined" ? await caches.open("football-v1").catch(() => undefined) : undefined);
        const data = await service.get(endpoint, url.searchParams);
        return jsonResponse(data);
      } catch (error) {
        if (error instanceof ValidationError) {
          return jsonResponse({ error: error.message }, 400);
        }
        if (error instanceof QuotaServiceError) {
          return jsonResponse({ error: error.message }, error.status);
        }
        if (error instanceof FootballApiError) {
          return jsonResponse(
            { error: "Football provider unavailable" },
            error.status === 429 ? 429 : 502
          );
        }
        return jsonResponse({ error: "Internal server error" }, 500);
      }
    }
  };
}
export default createWorker();
