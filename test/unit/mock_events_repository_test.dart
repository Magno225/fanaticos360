import 'package:flutter_test/flutter_test.dart';
import 'package:fanaticos360/features/football/data/mock_events_repository.dart';
import 'package:fanaticos360/features/football/data/mock_match_repository.dart';
import 'package:fanaticos360/features/football/domain/match_event_type.dart';
import 'package:fanaticos360/features/football/domain/match_status.dart';

void main() {
  final matchesRepository = MockMatchRepository();
  final eventsRepository = MockEventsRepository();
  test('Live match events respect elapsed time', () async {
    final matches = await matchesRepository.getMatches('39');
    final match = matches.firstWhere((item) => item.status == MatchStatus.live);
    final events = await eventsRepository.getEvents(match);
    expect(events.length, 6);
    expect(
      events.every((event) => event.minute <= match.elapsedMinutes!),
      isTrue,
    );
  });
  test('Finished match goals match the scoreboard', () async {
    final matches = await matchesRepository.getMatches('39');
    final match = matches.firstWhere(
      (item) => item.status == MatchStatus.finished,
    );
    final events = await eventsRepository.getEvents(match);
    final homeGoals = events.where(
      (event) => event.type == MatchEventType.goal && event.isHomeTeam,
    );
    final awayGoals = events.where(
      (event) => event.type == MatchEventType.goal && !event.isHomeTeam,
    );
    expect(homeGoals.length, match.homeScore);
    expect(awayGoals.length, match.awayScore);
    expect(events.length, 8);
  });
  test('Scheduled matches have no events', () async {
    final matches = await matchesRepository.getMatches('39');
    final match = matches.firstWhere(
      (item) => item.status == MatchStatus.scheduled,
    );
    final events = await eventsRepository.getEvents(match);
    expect(events, isEmpty);
  });
  test('Events are sorted from newest to oldest', () async {
    final matches = await matchesRepository.getMatches('39');
    final events = await eventsRepository.getEvents(matches.first);
    for (var i = 1; i < events.length; i++) {
      expect(events[i - 1].minute, greaterThanOrEqualTo(events[i].minute));
    }
  });
  test('Simulated events are correctly identified', () async {
    final matches = await matchesRepository.getMatches('39');
    final events = await eventsRepository.getEvents(matches.first);
    expect(events, isNotEmpty);
    expect(events.every((event) => event.isSimulated), isTrue);
  });
}
