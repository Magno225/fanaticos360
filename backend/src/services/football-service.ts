import type { Env } from "../config/environment.ts";
import { FootballApiClient } from "./football-api.ts";
import type { FootballEndpoint } from "./football-api.ts";
import { QuotaService } from "./quota-service.ts";
import { validateParams } from "../middleware/validate-params.ts";
import { FootballCache } from "./football-cache.ts";
export class FootballService {
  private readonly client: FootballApiClient;
  private readonly quota: QuotaService;
  private readonly cache: FootballCache;
  constructor(
    env: Env,
    fetcher: typeof fetch = fetch,
    cache?: Cache
  ) {
    this.client = new FootballApiClient(env, fetcher);
    this.quota = new QuotaService(env.QUOTA_COUNTER);
    this.cache = new FootballCache(cache);
  }
  async get(
    endpoint: FootballEndpoint,
    searchParams: URLSearchParams
  ): Promise<unknown> {
    const params = validateParams(endpoint, searchParams);
    const key = this.cache.key(endpoint, params);
    const cached = await this.cache.get(key);
    if (cached !== undefined) {
      return cached;
    }
    await this.quota.reserve();
    const data = await this.client.get(endpoint, params);
    await this.cache.put(
      key,
      data,
      this.cache.ttl(endpoint, params)
    );
    return data;
  }
}
