import '../../../core/network/football_api.dart';
import '../domain/football_match.dart';
import '../domain/football_player.dart';
import '../domain/lineup_repository.dart';
import '../domain/player_position.dart';
import '../domain/player_statistics.dart';
import '../domain/team_lineup.dart';

class ApiLineupRepository implements LineupRepository {
  final FootballApi api;
  ApiLineupRepository(this.api);
  @override
  Future<List<TeamLineup>> getLineups(FootballMatch match) async {
    final items = await api.get('fixtures/lineups', {'fixture': match.id});
    final lineups = <TeamLineup>[];
    for (final item in items) {
      final team = item['team'] as Map;
      final coach = item['coach'] as Map?;
      final name = team['name'].toString();
      if (name != match.homeTeam && name != match.awayTeam) {
        continue;
      }
      lineups.add(
        TeamLineup(
          matchId: match.id,
          teamName: name,
          isHomeTeam: name == match.homeTeam,
          formation: item['formation']?.toString() ?? 'N/D',
          coachName: coach?['name']?.toString() ?? 'N/D',
          starters: _players(item['startXI'], true),
          substitutes: _players(item['substitutes'], false),
          isSimulated: false,
        ),
      );
    }
    return lineups;
  }

  List<FootballPlayer> _players(dynamic items, bool isStarter) {
    if (items is! List) return [];
    final players = <FootballPlayer>[];
    for (final item in items) {
      final player = item['player'] as Map;
      final grid = player['grid']?.toString().split(':');
      if (player['id'] == null) continue;
      players.add(
        FootballPlayer(
          id: player['id'].toString(),
          name: player['name']?.toString() ?? 'N/D',
          number: _int(player['number']) ?? 0,
          position: _position(player['pos']),
          isStarter: isStarter,
          gridRow: grid?.length == 2 ? int.tryParse(grid![0]) : null,
          gridColumn: grid?.length == 2 ? int.tryParse(grid![1]) : null,
        ),
      );
    }
    return players;
  }

  PlayerPosition _position(dynamic value) {
    switch (value) {
      case 'G':
        return PlayerPosition.goalkeeper;
      case 'D':
        return PlayerPosition.defender;
      case 'F':
        return PlayerPosition.forward;
      default:
        return PlayerPosition.midfielder;
    }
  }

  int? _int(dynamic value) {
    return int.tryParse(value.toString());
  }

  @override
  Future<PlayerStatistics?> getPlayerStatistics(
    FootballMatch match,
    String playerId,
  ) async {
    final items = await api.get('fixtures/players', {'fixture': match.id});
    for (final team in items) {
      for (final item in (team['players'] as List? ?? [])) {
        final player = item['player'] as Map;
        if (player['id'].toString() != playerId) continue;
        final statistics = item['statistics'] as List?;
        if (statistics == null || statistics.isEmpty) {
          return null;
        }
        final s = statistics.first as Map;
        return PlayerStatistics(
          playerId: playerId,
          matchId: match.id,
          minutesPlayed: _int(s['games']?['minutes']),
          rating: double.tryParse(s['games']?['rating'].toString() ?? ''),
          goals: _int(s['goals']?['total']),
          assists: _int(s['goals']?['assists']),
          totalShots: _int(s['shots']?['total']),
          shotsOnTarget: _int(s['shots']?['on']),
          totalPasses: _int(s['passes']?['total']),
          tackles: _int(s['tackles']?['total']),
          saves: _int(s['goals']?['saves']),
          foulsCommitted: _int(s['fouls']?['committed']),
          yellowCards: _int(s['cards']?['yellow']),
          redCards: _int(s['cards']?['red']),
          isSimulated: false,
        );
      }
    }
    return null;
  }
}
