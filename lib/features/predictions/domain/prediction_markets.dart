import '../../football/domain/football_match.dart';
import 'prediction_selection.dart';

class PredictionMarkets {
  static List<PredictionSelection> forMatch(FootballMatch match) {
    PredictionSelection option(String market, String selection, double odds) {
      return PredictionSelection(
        matchId: match.id,
        matchName: '${match.homeTeam} vs ${match.awayTeam}',
        market: market,
        selection: selection,
        odds: odds,
      );
    }

    return [
      option('Resultado 1X2', match.homeTeam, 2.10),
      option('Resultado 1X2', 'Empate', 3.20),
      option('Resultado 1X2', match.awayTeam, 2.80),
      option('Total de goles', 'Mas de 2.5', 1.85),
      option('Total de goles', 'Menos de 2.5', 1.95),
      option('Ambos marcan', 'Si', 1.80),
      option('Ambos marcan', 'No', 2.00),
      option('Doble oportunidad', '1X', 1.35),
      option('Doble oportunidad', 'X2', 1.55),
      option('Doble oportunidad', '12', 1.40),
      option('Primer tiempo', 'Mas de 0.5 goles', 1.45),
      option('Primer tiempo', 'Menos de 0.5 goles', 2.60),
      option('Corners', 'Mas de 9.5', 1.90),
      option('Corners', 'Menos de 9.5', 1.90),
    ];
  }
}
