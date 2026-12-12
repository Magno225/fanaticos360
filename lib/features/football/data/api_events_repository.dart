import '../../../core/network/football_api.dart';
import '../domain/events_repository.dart';
import '../domain/football_match.dart';
import '../domain/match_event.dart';
import '../domain/match_event_type.dart';

class ApiEventsRepository implements EventsRepository {
  final FootballApi api;
  ApiEventsRepository(this.api);
  @override
  Future<List<MatchEvent>> getEvents(FootballMatch match) async {
    final items = await api.get('fixtures/events', {'fixture': match.id});
    final events = <MatchEvent>[];
    for (final item in items) {
      final type = _parseType(
        item['type'].toString(),
        item['detail'].toString(),
      );
      if (type == null) continue;
      final time = item['time'] as Map;
      final team = item['team'] as Map;
      final player = item['player'] as Map;
      final assist = item['assist'] as Map;
      final teamName = team['name'].toString();
      final minute = time['elapsed'] as int?;
      if (minute == null) continue;
      if (teamName != match.homeTeam && teamName != match.awayTeam) {
        continue;
      }
      events.add(
        MatchEvent(
          id: '${match.id}-event-${events.length}',
          matchId: match.id,
          minute: minute,
          extraMinute: time['extra'] as int?,
          teamName: teamName,
          isHomeTeam: teamName == match.homeTeam,
          playerName: player['name']?.toString() ?? 'N/D',
          relatedPlayerName: assist['name']?.toString(),
          type: type,
          description: item['detail']?.toString(),
          isSimulated: false,
        ),
      );
    }
    events.sort((a, b) {
      final result = b.minute.compareTo(a.minute);
      return result != 0
          ? result
          : (b.extraMinute ?? 0).compareTo(a.extraMinute ?? 0);
    });
    return events;
  }

  MatchEventType? _parseType(String type, String detail) {
    switch (type.toLowerCase()) {
      case 'goal':
        if (detail == 'Own Goal') {
          return MatchEventType.ownGoal;
        }
        if (detail == 'Missed Penalty') {
          return MatchEventType.missedPenalty;
        }
        return MatchEventType.goal;
      case 'card':
        if (detail == 'Yellow Card') {
          return MatchEventType.yellowCard;
        }
        if (detail == 'Red Card' || detail == 'Second Yellow card') {
          return MatchEventType.redCard;
        }
        return null;
      case 'subst':
        return MatchEventType.substitution;
      case 'var':
        return MatchEventType.varReview;
      default:
        return null;
    }
  }
}
