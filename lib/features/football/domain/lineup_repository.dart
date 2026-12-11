import 'football_match.dart';
import 'team_lineup.dart';
import 'player_statistics.dart';

abstract class LineupRepository {
  Future<List<TeamLineup>> getLineups(FootballMatch match);
  Future<PlayerStatistics?> getPlayerStatistics(
    FootballMatch match,
    String playerId,
  );
}
