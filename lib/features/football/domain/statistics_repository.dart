import 'football_match.dart';
import 'match_statistics.dart';

abstract class StatisticsRepository {
  Future<List<MatchStatistic>> getStatistics(FootballMatch match);
}
