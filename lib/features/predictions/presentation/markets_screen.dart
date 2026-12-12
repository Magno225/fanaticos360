import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../football/domain/football_match.dart';
import '../domain/prediction_markets.dart';
import 'providers/selection_provider.dart';

class MarketsScreen extends ConsumerWidget {
  final FootballMatch match;
  const MarketsScreen({super.key, required this.match});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selections = ref.watch(selectionProvider);
    final options = PredictionMarkets.forMatch(match);
    final markets = options.map((s) => s.market).toSet();
    return Scaffold(
      appBar: AppBar(title: const Text('Predicciones')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${match.homeTeam} vs ${match.awayTeam}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Cuotas simuladas - Sin dinero real',
            style: TextStyle(color: Colors.amber),
          ),
          const SizedBox(height: 16),
          for (final market in markets)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      market,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in options.where(
                          (s) => s.market == market,
                        ))
                          ChoiceChip(
                            label: Text(
                              '${option.selection} '
                              '${option.odds.toStringAsFixed(2)}',
                            ),
                            selected: selections.any(
                              (s) =>
                                  s.matchId == option.matchId &&
                                  s.market == option.market &&
                                  s.selection == option.selection,
                            ),
                            onSelected: (_) => ref
                                .read(selectionProvider.notifier)
                                .select(option),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: selections.isEmpty
                ? null
                : () => context.push('/prediction-builder'),
            child: Text('Ver prediccion (${selections.length})'),
          ),
        ),
      ),
    );
  }
}
