import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/football_match.dart';
import '../../domain/match_status.dart';
import '../providers/events_providers.dart';
import 'match_event_tile.dart';

class MatchEventsTab extends ConsumerWidget {
  final FootballMatch match;

  const MatchEventsTab({super.key, required this.match});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (match.status == MatchStatus.scheduled) {
      return const Center(child: Text('El partido aún no ha comenzado.'));
    }

    final events = ref.watch(matchEventsProvider(match));

    return events.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: TextButton(
          onPressed: () {
            ref.invalidate(matchEventsProvider(match));
          },
          child: const Text('Error al cargar eventos. Reintentar'),
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const Center(child: Text('No hay eventos disponibles'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length + 1,
          itemBuilder: (context, index) {
            if (index == items.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: Text(
                    'Inicio del encuentro',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              );
            }

            return MatchEventTile(event: items[index]);
          },
        );
      },
    );
  }
}
