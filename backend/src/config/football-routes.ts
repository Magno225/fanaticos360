import type {
  FootballEndpoint
} from "../services/football-api.ts";
const FOOTBALL_ROUTES = new Map<string, FootballEndpoint>([
  ["/api/football/fixtures", "/fixtures"],
  ["/api/football/fixtures/statistics", "/fixtures/statistics"],
  ["/api/football/fixtures/events", "/fixtures/events"],
  ["/api/football/fixtures/lineups", "/fixtures/lineups"],
  ["/api/football/fixtures/players", "/fixtures/players"],
  ["/api/football/leagues", "/leagues"],
  ["/api/football/standings", "/standings"]
]);
export function resolveFootballRoute(
  pathname: string
): FootballEndpoint | undefined {
  return FOOTBALL_ROUTES.get(pathname);
}
