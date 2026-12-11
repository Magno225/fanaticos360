import '../domain/football_match.dart';
import '../domain/football_player.dart';
import '../domain/lineup_repository.dart';
import '../domain/match_event_type.dart';
import '../domain/match_status.dart';
import '../domain/player_statistics.dart';
import '../domain/team_lineup.dart';
import '../domain/events_repository.dart';
import 'mock_lineup_generator.dart';

class MockLineupRepository implements LineupRepository {
  final EventsRepository eventsRepository;
  final generator = MockLineupGenerator();
  MockLineupRepository(this.eventsRepository);
  @override
  Future<List<TeamLineup>> getLineups(FootballMatch match) async {
    if (!match.isSimulated ||
        (match.status != MatchStatus.live &&
            match.status != MatchStatus.finished)) {
      return [];
    }
    return [generator.generate(match, true), generator.generate(match, false)];
  }

  @override
  Future<PlayerStatistics?> getPlayerStatistics(
    FootballMatch match,
    String playerId,
  ) async {
    final lineups = await getLineups(match);
    FootballPlayer? selected;
    for (final lineup in lineups) {
      for (final player in [...lineup.starters, ...lineup.substitutes]) {
        if (player.id == playerId) {
          selected = player;
        }
      }
    }
    if (selected == null) return null;
    final player = selected;
    final events = await eventsRepository.getEvents(match);
    final duration = match.status == MatchStatus.finished
        ? 90
        : match.elapsedMinutes ?? 0;
    var minutes = player.isStarter ? duration : 0;
    for (final event in events) {
      if (event.type == MatchEventType.substitution) {
        if (event.playerName == player.name) {
          minutes = duration - event.minute;
        }
        if (event.relatedPlayerName == player.name) {
          minutes = event.minute;
        }
      }
    }
    final goals = events
        .where(
          (event) =>
              event.type == MatchEventType.goal &&
              event.playerName == player.name,
        )
        .length;
    final assists = events
        .where(
          (event) =>
              event.type == MatchEventType.goal &&
              event.relatedPlayerName == player.name,
        )
        .length;
    final yellowCards = events
        .where(
          (event) =>
              event.type == MatchEventType.yellowCard &&
              event.playerName == player.name,
        )
        .length;
    final redCards = events
        .where(
          (event) =>
              event.type == MatchEventType.redCard &&
              event.playerName == player.name,
        )
        .length;
    return PlayerStatistics(
      playerId: player.id,
      matchId: match.id,
      minutesPlayed: minutes,
      goals: goals,
      assists: assists,
      yellowCards: yellowCards,
      redCards: redCards,
      isSimulated: true,
    );
  }
}
