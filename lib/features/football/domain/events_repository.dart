import 'football_match.dart';
import 'match_event.dart';

abstract class EventsRepository {
  Future<List<MatchEvent>> getEvents(FootballMatch match);
}
