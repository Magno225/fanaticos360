import '../domain/football_match.dart';
import '../domain/match_repository.dart';
import '../domain/match_status.dart';

class MockMatchRepository implements MatchRepository {
  static const teamsByCompetition = <String, List<String>>{
    '2': [
      'Real Madrid',
      'Bayern Munich',
      'Liverpool',
      'PSG',
      'Inter Milan',
      'Barcelona',
    ],
    '39': [
      'Arsenal',
      'Chelsea',
      'Liverpool',
      'Manchester City',
      'Manchester United',
      'Tottenham',
    ],
    '140': [
      'Real Madrid',
      'Barcelona',
      'Atletico Madrid',
      'Sevilla',
      'Valencia',
      'Villarreal',
    ],
    '135': ['Juventus', 'Inter Milan', 'AC Milan', 'Napoli', 'Roma', 'Lazio'],
    '78': [
      'Bayern Munich',
      'Borussia Dortmund',
      'RB Leipzig',
      'Bayer Leverkusen',
      'Stuttgart',
      'Eintracht Frankfurt',
    ],
    '61': ['PSG', 'Marseille', 'Monaco', 'Lyon', 'Lille', 'Nice'],
    '239': [
      'Millonarios',
      'Santa Fe',
      'Atletico Nacional',
      'Junior',
      'America de Cali',
      'Deportivo Cali',
    ],
  };

  @override
  Future<List<FootballMatch>> getMatches(String competitionId) async {
    final teams = teamsByCompetition[competitionId];

    if (teams == null) {
      return [];
    }

    final now = DateTime.now();

    return [
      FootballMatch(
        id: '$competitionId-1',
        competitionId: competitionId,
        homeTeam: teams[0],
        awayTeam: teams[1],
        kickoff: now.subtract(const Duration(hours: 3)),
        status: MatchStatus.finished,
        homeScore: 2,
        awayScore: 1,
        isSimulated: true,
      ),
      FootballMatch(
        id: '$competitionId-2',
        competitionId: competitionId,
        homeTeam: teams[2],
        awayTeam: teams[3],
        kickoff: now.subtract(const Duration(minutes: 80)),
        status: MatchStatus.live,
        homeScore: 1,
        awayScore: 1,
        elapsedMinutes: 65,
        isSimulated: true,
      ),
      FootballMatch(
        id: '$competitionId-3',
        competitionId: competitionId,
        homeTeam: teams[4],
        awayTeam: teams[5],
        kickoff: now.add(const Duration(hours: 3)),
        status: MatchStatus.scheduled,
        isSimulated: true,
      ),
    ];
  }
}
