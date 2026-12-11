import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/football_match.dart';
import '../../domain/football_player.dart';
import '../providers/lineup_providers.dart';

class PlayerStatisticsSheet extends ConsumerWidget {
  final FootballMatch match;
  final FootballPlayer player;
  const PlayerStatisticsSheet({
    super.key,
    required this.match,
    required this.player,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statistics = ref.watch(playerStatisticsProvider((match, player.id)));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 28, child: Text('${player.number}')),
            const SizedBox(height: 12),
            Text(
              player.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            if (match.isSimulated)
              const Text(
                'Datos simulados',
                style: TextStyle(color: Colors.amber),
              ),
            const SizedBox(height: 20),
            statistics.when(
              loading: () => const CircularProgressIndicator(),
              error: (error, stackTrace) => TextButton(
                onPressed: () => ref.invalidate(
                  playerStatisticsProvider((match, player.id)),
                ),
                child: const Text('Error al cargar. Reintentar'),
              ),
              data: (stats) {
                if (stats == null) {
                  return const Text('Estadisticas no disponibles');
                }
                return Column(
                  children: [
                    _stat('Minutos jugados', stats.minutesPlayed),
                    _stat('Goles', stats.goals),
                    _stat('Asistencias', stats.assists),
                    _stat('Tarjetas amarillas', stats.yellowCards),
                    _stat('Tarjetas rojas', stats.redCards),
                    _stat('Tiros totales', stats.totalShots),
                    _stat('Tiros al arco', stats.shotsOnTarget),
                    _stat('Pases totales', stats.totalPasses),
                    _stat('Pases precisos', stats.accuratePasses),
                    _stat('Calificacion', stats.rating),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, num? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value?.toString() ?? 'N/D',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
