import 'package:material_ui/material_ui.dart';

import '../../domain/match_statistics.dart';

class StatisticRow extends StatelessWidget {
  final MatchStatistic statistic;

  const StatisticRow({super.key, required this.statistic});

  @override
  Widget build(BuildContext context) {
    final total = statistic.homeValue + statistic.awayValue;

    final homeProgress = total == 0 ? 0.0 : statistic.homeValue / total;

    final awayProgress = total == 0 ? 0.0 : statistic.awayValue / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${statistic.homeValue}${statistic.suffix}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(statistic.name),
              Text(
                '${statistic.awayValue}${statistic.suffix}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: LinearProgressIndicator(
                    value: homeProgress,
                    minHeight: 6,
                    color: const Color(0xFF22C55E),
                    backgroundColor: const Color(0xFF303030),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: LinearProgressIndicator(
                  value: awayProgress,
                  minHeight: 6,
                  color: const Color(0xFF60A5FA),
                  backgroundColor: const Color(0xFF303030),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
