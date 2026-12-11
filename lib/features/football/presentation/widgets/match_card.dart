import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../domain/football_match.dart';
import '../../domain/match_status.dart';

class MatchCard extends StatelessWidget {
  final FootballMatch match;

  const MatchCard({super.key, required this.match});

  String get statusLabel {
    switch (match.status) {
      case MatchStatus.scheduled:
        return 'Programado';
      case MatchStatus.live:
        return "En directo - ${match.elapsedMinutes ?? 0}'";
      case MatchStatus.finished:
        return 'Finalizado';
      case MatchStatus.postponed:
        return 'Aplazado';
      case MatchStatus.cancelled:
        return 'Cancelado';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLive = match.status == MatchStatus.live;

    final statusColor = isLive ? const Color(0xFF22C55E) : Colors.grey;

    final hasScore = match.homeScore != null && match.awayScore != null;

    final centerText = hasScore
        ? '${match.homeScore} - ${match.awayScore}'
        : DateFormat('HH:mm').format(match.kickoff.toLocal());

    return Card(
      color: const Color(0xFF202020),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(statusLabel, style: TextStyle(color: statusColor)),
                if (match.isSimulated)
                  const Text(
                    'Simulado',
                    style: TextStyle(color: Colors.amber, fontSize: 11),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _team(match.homeTeam)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    centerText,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(child: _team(match.awayTeam)),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              DateFormat('dd/MM/yyyy').format(match.kickoff.toLocal()),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _team(String name) {
    return Column(
      children: [
        const Icon(Icons.shield_outlined, size: 38),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
