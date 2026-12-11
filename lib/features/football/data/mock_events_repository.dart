import '../domain/events_repository.dart';
import '../domain/football_match.dart';
import '../domain/match_event.dart';
import '../domain/match_event_type.dart';
import '../domain/match_status.dart';

class MockEventsRepository implements EventsRepository {
  @override
  Future<List<MatchEvent>> getEvents(FootballMatch match) async {
    if (!match.isSimulated ||
        (match.status != MatchStatus.live &&
            match.status != MatchStatus.finished)) {
      return [];
    }

    final events = <MatchEvent>[];

    void addEvent({
      required int minute,
      required bool isHome,
      required String player,
      required MatchEventType type,
      String? relatedPlayer,
      String? description,
    }) {
      events.add(
        MatchEvent(
          id: '${match.id}-event-${events.length + 1}',
          matchId: match.id,
          minute: minute,
          teamName: isHome ? match.homeTeam : match.awayTeam,
          isHomeTeam: isHome,
          playerName: player,
          type: type,
          isSimulated: true,
          relatedPlayerName: relatedPlayer,
          description: description,
        ),
      );
    }

    addEvent(
      minute: 23,
      isHome: true,
      player: 'Jugador local 11',
      type: MatchEventType.goal,
      relatedPlayer: 'Jugador local 10',
      description: 'Gol de jugada',
    );

    addEvent(
      minute: 31,
      isHome: true,
      player: 'Jugador local 4',
      type: MatchEventType.yellowCard,
      description: 'Falta',
    );

    addEvent(
      minute: 39,
      isHome: false,
      player: 'Jugador visitante 3',
      type: MatchEventType.yellowCard,
      description: 'Falta',
    );

    addEvent(
      minute: 51,
      isHome: false,
      player: 'Jugador visitante 9',
      type: MatchEventType.goal,
      relatedPlayer: 'Jugador visitante 7',
      description: 'Gol de jugada',
    );

    addEvent(
      minute: 58,
      isHome: true,
      player: 'Jugador local 5',
      type: MatchEventType.yellowCard,
      description: 'Falta',
    );

    addEvent(
      minute: 62,
      isHome: false,
      player: 'Jugador visitante 14',
      relatedPlayer: 'Jugador visitante 8',
      type: MatchEventType.substitution,
    );

    if (match.status == MatchStatus.finished) {
      addEvent(
        minute: 71,
        isHome: true,
        player: 'Jugador local 15',
        relatedPlayer: 'Jugador local 7',
        type: MatchEventType.substitution,
      );

      addEvent(
        minute: 83,
        isHome: true,
        player: 'Jugador local 9',
        relatedPlayer: 'Jugador local 10',
        type: MatchEventType.goal,
        description: 'Gol de jugada',
      );
    }

    final maxMinute = match.status == MatchStatus.live
        ? (match.elapsedMinutes ?? 0)
        : 90;

    final visibleEvents = events
        .where((event) => event.minute <= maxMinute)
        .toList();

    visibleEvents.sort((a, b) {
      final minuteComparison = b.minute.compareTo(a.minute);

      if (minuteComparison != 0) {
        return minuteComparison;
      }

      return (b.extraMinute ?? 0).compareTo(a.extraMinute ?? 0);
    });

    return visibleEvents;
  }
}
