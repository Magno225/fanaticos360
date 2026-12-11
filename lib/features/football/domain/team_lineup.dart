import 'football_player.dart';

class TeamLineup {
  final String matchId;
  final String teamName;
  final bool isHomeTeam;
  final String formation;
  final String coachName;
  final List<FootballPlayer> starters;
  final List<FootballPlayer> substitutes;
  final bool isSimulated;
  const TeamLineup({
    required this.matchId,
    required this.teamName,
    required this.isHomeTeam,
    required this.formation,
    required this.coachName,
    required this.starters,
    required this.substitutes,
    required this.isSimulated,
  });
}
