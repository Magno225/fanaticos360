import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock_events_repository.dart';
import '../../domain/events_repository.dart';
import '../../domain/football_match.dart';
import '../../domain/match_event.dart';

final eventsRepositoryProvider = Provider<EventsRepository>(
  (ref) => MockEventsRepository(),
);

final matchEventsProvider = FutureProvider.autoDispose
    .family<List<MatchEvent>, FootballMatch>((ref, match) {
      final repository = ref.watch(eventsRepositoryProvider);

      return repository.getEvents(match);
    });
