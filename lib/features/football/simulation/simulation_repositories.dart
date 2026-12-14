import '../domain/football_match.dart';
import '../domain/match_repository.dart';
import '../domain/match_event.dart';
import '../domain/events_repository.dart';
import '../domain/match_statistics.dart';
import '../domain/statistics_repository.dart';
import 'simulation_engine.dart';

class SimulatedMatchRepository implements MatchRepository {
  final SimulationEngine engine;

  SimulatedMatchRepository(this.engine);

  @override
  Future<List<FootballMatch>> getMatches(String competitionId) async {
    final now = DateTime.now();
    final round = engine.roundAt(now);

    return [
      ...engine.matches(competitionId, now),
      ...engine.matches(competitionId, now, round: round + 1),
      ...engine.matches(competitionId, now, round: round - 1),
    ];
  }
}

class SimulatedEventsRepository implements EventsRepository {
  final SimulationEngine engine;

  SimulatedEventsRepository(this.engine);

  @override
  Future<List<MatchEvent>> getEvents(FootballMatch match) async {
    final current = engine.snapshot(match, DateTime.now());
    return engine.events(current);
  }
}

class SimulatedStatisticsRepository implements StatisticsRepository {
  final SimulationEngine engine;

  SimulatedStatisticsRepository(this.engine);

  @override
  Future<List<MatchStatistic>> getStatistics(FootballMatch match) async {
    final current = engine.snapshot(match, DateTime.now());
    return engine.statistics(current);
  }
}
