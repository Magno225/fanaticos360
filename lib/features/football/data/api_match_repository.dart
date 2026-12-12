import '../../../core/network/football_api.dart';
import '../domain/football_match.dart';
import '../domain/match_repository.dart';
import '../domain/match_status.dart';

class ApiMatchRepository implements MatchRepository {
  final FootballApi api;
  ApiMatchRepository(this.api);
  @override
  Future<List<FootballMatch>> getMatches(String competitionId) async {
    final now = DateTime.now().toUtc();
    final date = now.toIso8601String().substring(0, 10);
    final items = await api.get('fixtures', {'date': date});
    final matches = <FootballMatch>[];
    for (final item in items) {
      final league = item['league'] as Map;
      if (league['id'].toString() != competitionId) {
        continue;
      }
      final fixture = item['fixture'] as Map;
      final teams = item['teams'] as Map;
      final goals = item['goals'] as Map;
      final status = fixture['status'] as Map;
      final mappedStatus = _parseStatus(status['short'].toString());
      if (mappedStatus == null) continue;
      matches.add(
        FootballMatch(
          id: fixture['id'].toString(),
          competitionId: competitionId,
          homeTeam: teams['home']['name'].toString(),
          awayTeam: teams['away']['name'].toString(),
          kickoff: DateTime.parse(fixture['date'].toString()),
          status: mappedStatus,
          homeScore: goals['home'] as int?,
          awayScore: goals['away'] as int?,
          elapsedMinutes: status['elapsed'] as int?,
          isSimulated: false,
        ),
      );
    }
    matches.sort((a, b) => a.kickoff.compareTo(b.kickoff));
    return matches;
  }

  MatchStatus? _parseStatus(String value) {
    switch (value) {
      case 'TBD':
      case 'NS':
        return MatchStatus.scheduled;
      case '1H':
      case 'HT':
      case '2H':
      case 'ET':
      case 'BT':
      case 'P':
      case 'LIVE':
        return MatchStatus.live;
      case 'FT':
      case 'AET':
      case 'PEN':
      case 'AWD':
      case 'WO':
        return MatchStatus.finished;
      case 'PST':
      case 'SUSP':
      case 'INT':
        return MatchStatus.postponed;
      case 'CANC':
      case 'ABD':
        return MatchStatus.cancelled;
      default:
        return null;
    }
  }
}
