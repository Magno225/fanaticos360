import 'package:material_ui/material_ui.dart';

import '../../domain/match_event.dart';
import '../../domain/match_event_type.dart';

class MatchEventTile extends StatelessWidget {
  final MatchEvent event;

  const MatchEventTile({super.key, required this.event});

  String get eventLabel {
    switch (event.type) {
      case MatchEventType.goal:
        return 'Gol';
      case MatchEventType.ownGoal:
        return 'Autogol';
      case MatchEventType.yellowCard:
        return 'Tarjeta amarilla';
      case MatchEventType.redCard:
        return 'Tarjeta roja';
      case MatchEventType.substitution:
        return 'Sustitución';
      case MatchEventType.missedPenalty:
        return 'Penalti fallado';
      case MatchEventType.varReview:
        return 'Revisión VAR';
    }
  }

  IconData get eventIcon {
    switch (event.type) {
      case MatchEventType.goal:
      case MatchEventType.ownGoal:
        return Icons.sports_soccer;
      case MatchEventType.yellowCard:
      case MatchEventType.redCard:
        return Icons.rectangle;
      case MatchEventType.substitution:
        return Icons.swap_horiz;
      case MatchEventType.missedPenalty:
        return Icons.cancel_outlined;
      case MatchEventType.varReview:
        return Icons.monitor;
    }
  }

  Color get eventColor {
    switch (event.type) {
      case MatchEventType.goal:
        return const Color(0xFF22C55E);
      case MatchEventType.yellowCard:
        return Colors.amber;
      case MatchEventType.redCard:
      case MatchEventType.ownGoal:
      case MatchEventType.missedPenalty:
        return Colors.redAccent;
      case MatchEventType.substitution:
        return Colors.lightBlueAccent;
      case MatchEventType.varReview:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final teamColor = event.isHomeTeam
        ? const Color(0xFF22C55E)
        : const Color(0xFF60A5FA);

    final relatedPlayer = event.relatedPlayerName;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF202020),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 44,
            child: Text(
              event.formattedMinute,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Icon(eventIcon, color: eventColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eventLabel,
                  style: TextStyle(
                    color: eventColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(event.playerName),
                if (relatedPlayer != null)
                  Text(
                    event.type == MatchEventType.substitution
                        ? 'Sale: $relatedPlayer'
                        : 'Asistencia: $relatedPlayer',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                if (event.description != null)
                  Text(
                    event.description!,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                const SizedBox(height: 4),
                Text(
                  event.teamName,
                  style: TextStyle(color: teamColor, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            width: 4,
            height: 46,
            decoration: BoxDecoration(
              color: teamColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}
