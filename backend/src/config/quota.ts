export const DAILY_REQUEST_LIMIT = 90;

export function getQuotaDay(
  now: Date = new Date()
): string {
  return now.toISOString().slice(0, 10);
}

export function getNextReset(
  now: Date = new Date()
): string {
  const reset = new Date(now.getTime());

  reset.setUTCHours(0, 0, 0, 0);
  reset.setUTCDate(reset.getUTCDate() + 1);

  return reset.toISOString();
}
