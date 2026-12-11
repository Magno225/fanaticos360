import 'match_event_type.dart';

class MatchEvent {
  final String id;
  final String matchId;
  final int minute;
  final int? extraMinute;
  final String teamName;
  final bool isHomeTeam;
  final String playerName;
  final String? relatedPlayerName;
  final MatchEventType type;
  final bool isSimulated;
  final String? description;

  const MatchEvent({
    required this.id,
    required this.matchId,
    required this.minute,
    required this.teamName,
    required this.isHomeTeam,
    required this.playerName,
    required this.type,
    required this.isSimulated,
    this.extraMinute,
    this.relatedPlayerName,
    this.description,
  });

  String get formattedMinute {
    if (extraMinute != null && extraMinute! > 0) {
      return "$minute+$extraMinute'";
    }

    return "$minute'";
  }
}
