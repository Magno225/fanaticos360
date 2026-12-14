import 'package:flutter_test/flutter_test.dart';

import 'package:fanaticos360/features/football/simulation/simulation_engine.dart';
import 'package:fanaticos360/features/football/domain/match_status.dart';
import 'package:fanaticos360/features/football/domain/match_event_type.dart';

void main() {
  final engine = SimulationEngine();

  final start = DateTime.fromMillisecondsSinceEpoch(
    420000 * 1000000,
    isUtc: true,
  );

  final match = engine.matches('39', start).first;

  test('Generates three matches per competition', () {
    expect(engine.matches('39', start).length, 3);
  });

  test('Teams do not repeat within a round', () {
    final matches = engine.matches('39', start);

    final teams = matches.expand((m) => [m.homeTeam, m.awayTeam]).toSet();

    expect(teams.length, 6);
  });

  test('Unknown competition returns no matches', () {
    expect(engine.matches('unknown', start), isEmpty);
  });

  test('Match starts scheduled', () {
    expect(match.status, MatchStatus.scheduled);
  });

  test('Match becomes live at kickoff', () {
    final live = engine.snapshot(match, match.kickoff);

    expect(live.status, MatchStatus.live);
    expect(live.elapsedMinutes, 0);
  });

  test('Half time occurs after 150 seconds', () {
    final live = engine.snapshot(
      match,
      match.kickoff.add(const Duration(seconds: 150)),
    );

    expect(live.elapsedMinutes, 45);
  });

  test('Match finishes after five minutes', () {
    final finished = engine.snapshot(
      match,
      match.kickoff.add(const Duration(minutes: 5)),
    );

    expect(finished.status, MatchStatus.finished);
    expect(finished.elapsedMinutes, 90);
  });

  test('Results remain stable after engine recreation', () {
    final end = match.kickoff.add(const Duration(minutes: 5));

    final first = engine.snapshot(match, end);
    final second = SimulationEngine().findMatch(match.id, end)!;

    expect(first.homeScore, second.homeScore);
    expect(first.awayScore, second.awayScore);
    expect(first.homeTeam, second.homeTeam);
    expect(first.awayTeam, second.awayTeam);
  });

  test('Final score matches generated goals', () {
    final finished = engine.snapshot(
      match,
      match.kickoff.add(const Duration(minutes: 5)),
    );

    final goals = engine
        .events(finished)
        .where((e) => e.type == MatchEventType.goal);

    expect(goals.where((e) => e.isHomeTeam).length, finished.homeScore);

    expect(goals.where((e) => !e.isHomeTeam).length, finished.awayScore);
  });

  test('Future events remain hidden', () {
    final live = engine.snapshot(
      match,
      match.kickoff.add(const Duration(seconds: 60)),
    );

    expect(
      engine.events(live).every((e) => e.minute <= live.elapsedMinutes!),
      isTrue,
    );
  });

  test('Statistics remain consistent with scores', () {
    final finished = engine.snapshot(
      match,
      match.kickoff.add(const Duration(minutes: 5)),
    );

    final stats = engine.statistics(finished);

    final possession = stats.firstWhere((s) => s.name == 'Posesion');

    final shots = stats.firstWhere((s) => s.name == 'Tiros totales');

    final onTarget = stats.firstWhere((s) => s.name == 'Tiros al arco');

    expect(possession.homeValue + possession.awayValue, 100);

    expect(onTarget.homeValue, greaterThanOrEqualTo(finished.homeScore!));

    expect(onTarget.awayValue, greaterThanOrEqualTo(finished.awayScore!));

    expect(shots.homeValue, greaterThanOrEqualTo(onTarget.homeValue));

    expect(shots.awayValue, greaterThanOrEqualTo(onTarget.awayValue));
  });

  test('Previous matches can be recovered', () {
    final later = start.add(const Duration(days: 2));

    final recovered = engine.findMatch(match.id, later);

    expect(recovered, isNotNull);
    expect(recovered!.status, MatchStatus.finished);
  });
}
