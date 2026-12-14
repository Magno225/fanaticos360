import 'dart:math';

import '../data/mock_match_repository.dart';
import '../domain/football_match.dart';
import '../domain/match_status.dart';
import '../domain/match_event.dart';
import '../domain/match_event_type.dart';
import '../domain/match_statistics.dart';

class SimulationEngine {
  static const preparationSeconds = 120;
  static const matchSeconds = 300;
  static const roundSeconds = 420;

  int _seed(String value) {
    var hash = 17;

    for (final unit in value.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }

    return hash;
  }

  int roundAt(DateTime now) {
    return now.millisecondsSinceEpoch ~/ (roundSeconds * 1000);
  }

  List<FootballMatch> matches(
    String competitionId,
    DateTime now, {
    int? round,
  }) {
    final catalog = MockMatchRepository.teamsByCompetition[competitionId];

    if (catalog == null) return [];

    final currentRound = round ?? roundAt(now);

    final teams = [...catalog]
      ..shuffle(Random(_seed('$competitionId-$currentRound')));

    final kickoff = DateTime.fromMillisecondsSinceEpoch(
      (currentRound * roundSeconds + preparationSeconds) * 1000,
      isUtc: true,
    ).toLocal();

    return List.generate(teams.length ~/ 2, (index) {
      final match = FootballMatch(
        id: 'sim-$competitionId-$currentRound-$index',
        competitionId: competitionId,
        homeTeam: teams[index * 2],
        awayTeam: teams[index * 2 + 1],
        kickoff: kickoff,
        status: MatchStatus.scheduled,
        isSimulated: true,
      );

      return snapshot(match, now);
    });
  }

  FootballMatch? findMatch(String id, DateTime now) {
    final parts = id.split('-');

    if (parts.length != 4 || parts.first != 'sim') {
      return null;
    }

    final round = int.tryParse(parts[2]);

    if (round == null || round < 0) return null;

    for (final match in matches(parts[1], now, round: round)) {
      if (match.id == id) return match;
    }

    return null;
  }

  FootballMatch snapshot(FootballMatch match, DateTime now) {
    final elapsed = now.difference(match.kickoff).inMilliseconds;

    final status = elapsed < 0
        ? MatchStatus.scheduled
        : elapsed >= matchSeconds * 1000
        ? MatchStatus.finished
        : MatchStatus.live;

    final minute = (elapsed * 90 ~/ (matchSeconds * 1000)).clamp(0, 90).toInt();

    final goals = allEvents(match)
        .where((e) => e.type == MatchEventType.goal && e.minute <= minute)
        .toList();

    return FootballMatch(
      id: match.id,
      competitionId: match.competitionId,
      homeTeam: match.homeTeam,
      awayTeam: match.awayTeam,
      kickoff: match.kickoff,
      status: status,
      homeScore: status == MatchStatus.scheduled
          ? null
          : goals.where((e) => e.isHomeTeam).length,
      awayScore: status == MatchStatus.scheduled
          ? null
          : goals.where((e) => !e.isHomeTeam).length,
      elapsedMinutes: minute,
      isSimulated: true,
    );
  }

  List<MatchEvent> allEvents(FootballMatch match) {
    final random = Random(_seed('${match.id}-events-v1'));
    final events = <MatchEvent>[];

    for (final home in [true, false]) {
      final side = home ? 'local' : 'visitante';

      void generate(MatchEventType type, int count) {
        for (var i = 0; i < count; i++) {
          events.add(
            MatchEvent(
              id: '${match.id}-${events.length}',
              matchId: match.id,
              minute: 1 + random.nextInt(90),
              teamName: home ? match.homeTeam : match.awayTeam,
              isHomeTeam: home,
              playerName: 'Jugador $side ${2 + random.nextInt(10)}',
              type: type,
              isSimulated: true,
            ),
          );
        }
      }

      final goals = List.generate(
        12,
        (_) => random.nextDouble() < (home ? 0.15 : 0.11),
      ).where((goal) => goal).length;

      generate(MatchEventType.goal, goals);
      generate(MatchEventType.yellowCard, random.nextInt(5));
      generate(MatchEventType.redCard, random.nextDouble() < 0.08 ? 1 : 0);
    }

    events.sort((a, b) => b.minute.compareTo(a.minute));

    return events;
  }

  List<MatchEvent> events(FootballMatch match) {
    if (match.status == MatchStatus.scheduled) return [];

    final minute = match.status == MatchStatus.finished
        ? 90
        : match.elapsedMinutes ?? 0;

    return allEvents(match).where((e) => e.minute <= minute).toList();
  }

  List<MatchStatistic> statistics(FootballMatch match) {
    if (match.status == MatchStatus.scheduled) return [];

    final minute = match.status == MatchStatus.finished
        ? 90
        : match.elapsedMinutes ?? 0;

    final random = Random(_seed('${match.id}-stats-v1'));
    final visible = events(match);

    int count(bool home, MatchEventType type) {
      return visible
          .where((e) => e.isHomeTeam == home && e.type == type)
          .length;
    }

    int progress(int total) => total * minute ~/ 90;

    final homeGoals = count(true, MatchEventType.goal);
    final awayGoals = count(false, MatchEventType.goal);

    final homeOnTarget = homeGoals + progress(2 + random.nextInt(6));
    final awayOnTarget = awayGoals + progress(2 + random.nextInt(6));

    final homeShots = homeOnTarget + progress(3 + random.nextInt(9));
    final awayShots = awayOnTarget + progress(3 + random.nextInt(9));

    final possession = 40 + random.nextInt(21);

    final homeCorners = progress(2 + random.nextInt(8));
    final awayCorners = progress(2 + random.nextInt(8));

    final homeYellow = count(true, MatchEventType.yellowCard);
    final awayYellow = count(false, MatchEventType.yellowCard);

    final homeRed = count(true, MatchEventType.redCard);
    final awayRed = count(false, MatchEventType.redCard);

    return [
      MatchStatistic(
        name: 'Posesion',
        homeValue: possession,
        awayValue: 100 - possession,
        suffix: '%',
      ),
      MatchStatistic(
        name: 'Tiros totales',
        homeValue: homeShots,
        awayValue: awayShots,
      ),
      MatchStatistic(
        name: 'Tiros al arco',
        homeValue: homeOnTarget,
        awayValue: awayOnTarget,
      ),
      MatchStatistic(
        name: 'Corners',
        homeValue: homeCorners,
        awayValue: awayCorners,
      ),
      MatchStatistic(
        name: 'Faltas',
        homeValue: homeYellow + homeRed + progress(5 + random.nextInt(10)),
        awayValue: awayYellow + awayRed + progress(5 + random.nextInt(10)),
      ),
      MatchStatistic(
        name: 'Tarjetas amarillas',
        homeValue: homeYellow,
        awayValue: awayYellow,
      ),
      MatchStatistic(
        name: 'Tarjetas rojas',
        homeValue: homeRed,
        awayValue: awayRed,
      ),
    ];
  }
}
