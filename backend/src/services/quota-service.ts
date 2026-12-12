import type { QuotaDecision } from "./quota-policy.ts";
import { DAILY_REQUEST_LIMIT } from "../config/quota.ts";
export class QuotaServiceError extends Error {
  readonly status: number;
  constructor(message: string, status: number) {
    super(message);
    this.name = "QuotaServiceError";
    this.status = status;
  }
}
export class QuotaService {
  private readonly namespace: DurableObjectNamespace;
  constructor(namespace: DurableObjectNamespace) {
    this.namespace = namespace;
  }
  async reserve(): Promise<QuotaDecision> {
    try {
      const id = this.namespace.idFromName("global");
      const counter = this.namespace.get(id);
      const response = await counter.fetch(
        "https://quota.internal/reserve",
        { method: "POST" }
      );
      if (response.status === 429) {
        throw new QuotaServiceError(
          "Daily request quota exhausted",
          429
        );
      }
      if (response.status !== 200) {
        throw new QuotaServiceError(
          "Quota service unavailable",
          503
        );
      }
      const data = await response.json() as QuotaDecision;
      if (
        !data ||
        data.allowed !== true ||
        data.limit !== DAILY_REQUEST_LIMIT ||
        !data.state ||
        !Number.isSafeInteger(data.state.used) ||
        data.state.used < 1 ||
        data.state.used > DAILY_REQUEST_LIMIT ||
        data.remaining !== data.limit - data.state.used ||
        typeof data.resetAt !== "string" ||
        !Number.isFinite(Date.parse(data.resetAt))
      ) {
        throw new QuotaServiceError(
          "Invalid quota response",
          503
        );
      }
      return data;
    } catch (error) {
      if (error instanceof QuotaServiceError) {
        throw error;
      }
      throw new QuotaServiceError(
        "Quota service unavailable",
        503
      );
    }
  }
}
