import 'match_status.dart';

class FootballMatch {
  final String id;
  final String competitionId;
  final String homeTeam;
  final String awayTeam;
  final DateTime kickoff;
  final MatchStatus status;
  final int? homeScore;
  final int? awayScore;
  final int? elapsedMinutes;
  final bool isSimulated;

  const FootballMatch({
    required this.id,
    required this.competitionId,
    required this.homeTeam,
    required this.awayTeam,
    required this.kickoff,
    required this.status,
    required this.isSimulated,
    this.homeScore,
    this.awayScore,
    this.elapsedMinutes,
  });
}
