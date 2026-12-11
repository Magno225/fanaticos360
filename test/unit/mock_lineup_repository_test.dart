import 'package:flutter_test/flutter_test.dart';
import 'package:fanaticos360/features/football/data/mock_lineup_repository.dart';
import 'package:fanaticos360/features/football/data/mock_events_repository.dart';
import 'package:fanaticos360/features/football/data/mock_match_repository.dart';
import 'package:fanaticos360/features/football/domain/match_status.dart';

void main() {
  final matchesRepository = MockMatchRepository();
  final repository = MockLineupRepository(MockEventsRepository());
  test('Each match has two team lineups', () async {
    final matches = await matchesRepository.getMatches('39');
    final lineups = await repository.getLineups(matches.first);
    expect(lineups.length, 2);
    expect(lineups.first.isHomeTeam, isTrue);
    expect(lineups.last.isHomeTeam, isFalse);
  });
  test('Each team has eleven starters and seven substitutes', () async {
    final matches = await matchesRepository.getMatches('39');
    final lineups = await repository.getLineups(matches.first);
    for (final lineup in lineups) {
      expect(lineup.starters.length, 11);
      expect(lineup.substitutes.length, 7);
      expect(lineup.starters.every((p) => p.isStarter), isTrue);
      expect(lineup.substitutes.every((p) => !p.isStarter), isTrue);
    }
  });
  test('Tactical formations are correctly assigned', () async {
    final matches = await matchesRepository.getMatches('39');
    final lineups = await repository.getLineups(matches.first);
    expect(lineups.first.formation, '4-3-3');
    expect(lineups.last.formation, '4-4-2');
    for (final lineup in lineups) {
      final rows = [
        for (var row = 1; row <= 4; row++)
          lineup.starters.where((p) => p.gridRow == row).length,
      ];
      expect(rows, lineup.isHomeTeam ? [1, 4, 3, 3] : [1, 4, 4, 2]);
    }
  });
  test('Player identifiers are unique', () async {
    final matches = await matchesRepository.getMatches('39');
    final lineups = await repository.getLineups(matches.first);
    final players = [
      for (final lineup in lineups) ...[
        ...lineup.starters,
        ...lineup.substitutes,
      ],
    ];
    expect(players.length, 36);
    expect(players.map((p) => p.id).toSet().length, 36);
  });
  test('Individual goals match the final scoreboard', () async {
    final matches = await matchesRepository.getMatches('39');
    final match = matches.firstWhere((m) => m.status == MatchStatus.finished);
    final lineups = await repository.getLineups(match);
    for (final lineup in lineups) {
      var goals = 0;
      for (final player in [...lineup.starters, ...lineup.substitutes]) {
        final stats = await repository.getPlayerStatistics(match, player.id);
        goals += stats?.goals ?? 0;
      }
      expect(goals, lineup.isHomeTeam ? match.homeScore : match.awayScore);
    }
  });
  test('Goals and assists match live events', () async {
    final matches = await matchesRepository.getMatches('39');
    final match = matches.firstWhere((m) => m.status == MatchStatus.live);
    final scorer = await repository.getPlayerStatistics(
      match,
      '${match.id}-local-11',
    );
    final assistant = await repository.getPlayerStatistics(
      match,
      '${match.id}-local-10',
    );
    expect(scorer?.goals, 1);
    expect(assistant?.assists, 1);
  });
  test('Substitution minutes are correctly calculated', () async {
    final matches = await matchesRepository.getMatches('39');
    final match = matches.firstWhere((m) => m.status == MatchStatus.live);
    final outgoing = await repository.getPlayerStatistics(
      match,
      '${match.id}-visitante-8',
    );
    final incoming = await repository.getPlayerStatistics(
      match,
      '${match.id}-visitante-14',
    );
    expect(outgoing?.minutesPlayed, 62);
    expect(incoming?.minutesPlayed, 3);
    expect(
      outgoing!.minutesPlayed! + incoming!.minutesPlayed!,
      match.elapsedMinutes,
    );
  });
  test('Scheduled matches have no simulated lineups', () async {
    final matches = await matchesRepository.getMatches('39');
    final match = matches.firstWhere((m) => m.status == MatchStatus.scheduled);
    expect(await repository.getLineups(match), isEmpty);
  });
  test('Unused substitutes have zero minutes', () async {
    final matches = await matchesRepository.getMatches('39');
    final match = matches.firstWhere((m) => m.status == MatchStatus.live);
    final stats = await repository.getPlayerStatistics(
      match,
      '${match.id}-visitante-18',
    );
    expect(stats?.minutesPlayed, 0);
    expect(stats?.goals, 0);
    expect(stats?.assists, 0);
  });
  test('Unknown statistics remain null and data is simulated', () async {
    final matches = await matchesRepository.getMatches('39');
    final match = matches.first;
    final lineups = await repository.getLineups(match);
    final stats = await repository.getPlayerStatistics(
      match,
      '${match.id}-local-11',
    );
    expect(lineups.every((l) => l.isSimulated), isTrue);
    expect(stats, isNotNull);
    expect(stats!.isSimulated, isTrue);
    expect(stats.rating, isNull);
    expect(stats.totalPasses, isNull);
    expect(stats.totalShots, isNull);
    expect(await repository.getPlayerStatistics(match, 'unknown'), isNull);
  });
}
