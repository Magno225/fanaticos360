import '../domain/competition.dart';

class CompetitionCatalog {
  CompetitionCatalog._();

  static const competitions = <Competition>[
    Competition(
      id: '2',
      name: 'UEFA Champions League',
      country: 'Europa',
      symbol: '🏆',
    ),
    Competition(
      id: '39',
      name: 'Premier League',
      country: 'Inglaterra',
      symbol: '🏴',
    ),
    Competition(id: '140', name: 'LaLiga', country: 'España', symbol: '🇪🇸'),
    Competition(id: '135', name: 'Serie A', country: 'Italia', symbol: '🇮🇹'),
    Competition(
      id: '78',
      name: 'Bundesliga',
      country: 'Alemania',
      symbol: '🇩🇪',
    ),
    Competition(id: '61', name: 'Ligue 1', country: 'Francia', symbol: '🇫🇷'),
    Competition(
      id: '239',
      name: 'Liga BetPlay',
      country: 'Colombia',
      symbol: '🇨🇴',
    ),
  ];

  static Competition? findById(String id) {
    for (final competition in competitions) {
      if (competition.id == id) {
        return competition;
      }
    }
    return null;
  }
}
