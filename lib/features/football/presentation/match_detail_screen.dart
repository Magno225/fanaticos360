import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/competition_catalog.dart';
import '../domain/football_match.dart';
import '../domain/match_status.dart';
import 'providers/statistics_providers.dart';
import 'widgets/match_card.dart';
import 'widgets/match_events_tab.dart';
import 'widgets/match_lineups_tab.dart';
import 'widgets/statistic_row.dart';

class MatchDetailScreen extends ConsumerWidget {
  final FootballMatch match;

  const MatchDetailScreen({super.key, required this.match});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final competition = CompetitionCatalog.findById(match.competitionId);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(title: const Text('Detalle del partido')),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      competition?.name ?? 'Fútbol',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    if (match.isSimulated)
                      const Text(
                        'Datos simulados - Demostración',
                        style: TextStyle(color: Colors.amber),
                      ),
                    const SizedBox(height: 12),
                    MatchCard(match: match),
                    if (match.status == MatchStatus.scheduled)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: FilledButton(
                          onPressed: () =>
                              context.push('/markets', extra: match),
                          child: const Text('Crear prediccion'),
                        ),
                      ),
                  ],
                ),
              ),
              const TabBar(
                tabs: [
                  Tab(text: 'Estadísticas'),
                  Tab(text: 'Eventos'),
                  Tab(text: 'Alineaciones'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildStatistics(ref),
                    MatchEventsTab(match: match),
                    MatchLineupsTab(match: match),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatistics(WidgetRef ref) {
    if (match.status == MatchStatus.scheduled) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'El partido aún no ha comenzado.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final statistics = ref.watch(matchStatisticsProvider(match));

    return statistics.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: TextButton(
          onPressed: () {
            ref.invalidate(matchStatisticsProvider(match));
          },
          child: const Text('Error al cargar. Reintentar'),
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const Center(child: Text('No hay estadísticas disponibles'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return StatisticRow(statistic: items[index]);
          },
        );
      },
    );
  }
}
