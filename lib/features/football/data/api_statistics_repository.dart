import '../../../core/network/football_api.dart';
import '../domain/football_match.dart';
import '../domain/match_statistics.dart';
import '../domain/statistics_repository.dart';

class ApiStatisticsRepository implements StatisticsRepository {
  final FootballApi api;
  ApiStatisticsRepository(this.api);
  @override
  Future<List<MatchStatistic>> getStatistics(FootballMatch match) async {
    final items = await api.get('fixtures/statistics', {'fixture': match.id});
    final teams = <String, Map<String, int>>{};
    for (final item in items) {
      final team = item['team'] as Map;
      final values = <String, int>{};
      for (final stat in item['statistics'] as List) {
        final value = int.tryParse(
          stat['value'].toString().replaceAll('%', ''),
        );
        if (value != null) {
          values[stat['type'].toString()] = value;
        }
      }
      teams[team['name'].toString()] = values;
    }
    final home = teams[match.homeTeam];
    final away = teams[match.awayTeam];
    if (home == null || away == null) return [];
    const labels = {
      'Ball Possession': 'Posesión',
      'Total Shots': 'Tiros totales',
      'Shots on Goal': 'Tiros al arco',
      'Shots off Goal': 'Tiros desviados',
      'Corner Kicks': 'Córners',
      'Fouls': 'Faltas',
      'Yellow Cards': 'Tarjetas amarillas',
      'Red Cards': 'Tarjetas rojas',
      'Offsides': 'Fuera de juego',
      'Goalkeeper Saves': 'Atajadas',
      'Total passes': 'Pases totales',
      'Passes accurate': 'Pases precisos',
      'Passes %': 'Precisión de pases',
    };
    return [
      for (final entry in labels.entries)
        if (home.containsKey(entry.key) && away.containsKey(entry.key))
          MatchStatistic(
            name: entry.value,
            homeValue: home[entry.key]!,
            awayValue: away[entry.key]!,
            suffix: entry.key == 'Ball Possession' || entry.key == 'Passes %'
                ? '%'
                : '',
          ),
    ];
  }
}
