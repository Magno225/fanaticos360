import '../../../core/config/app_config.dart';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/competition.dart';
import '../domain/match_status.dart';
import 'providers/match_providers.dart';
import 'widgets/match_card.dart';

class CompetitionScreen extends ConsumerStatefulWidget {
  final Competition competition;

  const CompetitionScreen({super.key, required this.competition});

  @override
  ConsumerState<CompetitionScreen> createState() => _CompetitionScreenState();
}

class _CompetitionScreenState extends ConsumerState<CompetitionScreen> {
  MatchStatus? selectedStatus;

  @override
  Widget build(BuildContext context) {
    final matches = ref.watch(matchesProvider(widget.competition.id));

    return Scaffold(
      appBar: AppBar(title: Text(widget.competition.name)),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                AppConfig.realDataEnabled
                    ? 'Datos reales - Pueden estar almacenados'
                    : 'Datos simulados - Demostracion',
                style: TextStyle(color: Colors.amber),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _filter('Todos', null),
                  _filter('En directo', MatchStatus.live),
                  _filter('Proximos', MatchStatus.scheduled),
                  _filter('Finalizados', MatchStatus.finished),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: matches.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('No se pudieron cargar los partidos'),
                      TextButton(
                        onPressed: () {
                          ref.invalidate(
                            matchesProvider(widget.competition.id),
                          );
                        },
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
                data: (items) {
                  final filtered = items.where((match) {
                    return selectedStatus == null ||
                        match.status == selectedStatus;
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text('No hay partidos disponibles'),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final match = filtered[index];

                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          context.push('/match/${match.id}', extra: match);
                        },
                        child: MatchCard(match: match),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filter(String label, MatchStatus? status) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selectedStatus == status,
        onSelected: (_) {
          setState(() {
            selectedStatus = status;
          });
        },
      ),
    );
  }
}
