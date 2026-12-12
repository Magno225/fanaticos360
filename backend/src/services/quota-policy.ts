import {
  DAILY_REQUEST_LIMIT,
  getQuotaDay,
  getNextReset
} from "../config/quota.ts";

export interface QuotaState {
  day: string;
  used: number;
}

export interface QuotaDecision {
  allowed: boolean;
  state: QuotaState;
  limit: number;
  remaining: number;
  resetAt: string;
}

export function reserveRequest(
  previous: QuotaState | null,
  now: Date = new Date()
): QuotaDecision {
  const day = getQuotaDay(now);

  if (previous && (
    !Number.isSafeInteger(previous.used) ||
    previous.used < 0 ||
    previous.day > day
  )) {
    throw new Error("Invalid quota state");
  }

  const used = previous?.day === day
    ? previous.used
    : 0;

  const allowed = used < DAILY_REQUEST_LIMIT;
  const nextUsed = allowed ? used + 1 : used;

  return {
    allowed,
    state: {
      day,
      used: nextUsed
    },
    limit: DAILY_REQUEST_LIMIT,
    remaining: Math.max(
      0,
      DAILY_REQUEST_LIMIT - nextUsed
    ),
    resetAt: getNextReset(now)
  };
}
