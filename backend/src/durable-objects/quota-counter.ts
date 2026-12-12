import {
  reserveRequest
} from "../services/quota-policy.ts";
import type {
  QuotaState,
  QuotaDecision
} from "../services/quota-policy.ts";
const STORAGE_KEY = "daily-quota";
export class QuotaCounter {
  private readonly storage: DurableObjectStorage;
  constructor(state: DurableObjectState) {
    this.storage = state.storage;
  }
  private async reserve(): Promise<QuotaDecision> {
    return this.storage.transaction(async (txn) => {
      const previous = await txn.get<QuotaState>(
        STORAGE_KEY
      );
      const decision = reserveRequest(
        previous ?? null
      );
      if (decision.allowed) {
        await txn.put(STORAGE_KEY, decision.state);
      }
      return decision;
    });
  }
  async fetch(request: Request): Promise<Response> {
    const url = new URL(request.url);
    if (url.pathname !== "/reserve") {
      return Response.json(
        { error: "Endpoint not found" },
        { status: 404 }
      );
    }
    if (request.method !== "POST") {
      return Response.json(
        { error: "Method not allowed" },
        { status: 405, headers: { Allow: "POST" } }
      );
    }
    try {
      const decision = await this.reserve();
      return Response.json(decision, {
        status: decision.allowed ? 200 : 429,
        headers: {
          "Cache-Control": "no-store"
        }
      });
    } catch {
      return Response.json(
        { error: "Quota service unavailable" },
        { status: 503 }
      );
    }
  }
}
