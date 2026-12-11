import '../domain/football_match.dart';
import '../domain/match_statistics.dart';
import '../domain/match_status.dart';
import '../domain/statistics_repository.dart';

class MockStatisticsRepository implements StatisticsRepository {
  @override
  Future<List<MatchStatistic>> getStatistics(FootballMatch match) async {
    if (!match.isSimulated ||
        (match.status != MatchStatus.live &&
            match.status != MatchStatus.finished)) {
      return [];
    }

    final isLive = match.status == MatchStatus.live;

    return [
      const MatchStatistic(
        name: 'Posesión',
        homeValue: 54,
        awayValue: 46,
        suffix: '%',
      ),
      MatchStatistic(
        name: 'Tiros totales',
        homeValue: isLive ? 12 : 17,
        awayValue: isLive ? 9 : 13,
      ),
      MatchStatistic(
        name: 'Tiros al arco',
        homeValue: isLive ? 5 : 8,
        awayValue: isLive ? 4 : 6,
      ),
      MatchStatistic(
        name: 'Córners',
        homeValue: isLive ? 6 : 8,
        awayValue: isLive ? 3 : 5,
      ),
      MatchStatistic(
        name: 'Faltas',
        homeValue: isLive ? 8 : 12,
        awayValue: isLive ? 10 : 14,
      ),
      const MatchStatistic(
        name: 'Tarjetas amarillas',
        homeValue: 2,
        awayValue: 1,
      ),
      const MatchStatistic(name: 'Tarjetas rojas', homeValue: 0, awayValue: 0),
    ];
  }
}
