import '../../football/simulation/simulation_engine.dart';
import '../../football/domain/match_status.dart';
import '../../football/domain/match_event_type.dart';
import 'prediction.dart';
import 'prediction_selection.dart';

class PredictionEvaluator {
  final SimulationEngine engine;

  PredictionEvaluator(this.engine);

  bool canRegister(Prediction prediction, DateTime now) {
    return prediction.selections.every((selection) {
      final match = engine.findMatch(selection.matchId, now);

      return match != null && match.status == MatchStatus.scheduled;
    });
  }

  bool? evaluateSelection(PredictionSelection selection, DateTime now) {
    final match = engine.findMatch(selection.matchId, now);

    if (match == null || match.status != MatchStatus.finished) {
      return null;
    }

    final home = match.homeScore!;
    final away = match.awayScore!;
    final total = home + away;

    switch (selection.market) {
      case 'Resultado 1X2':
        final winner = home > away
            ? match.homeTeam
            : away > home
            ? match.awayTeam
            : 'Empate';

        return selection.selection == winner;

      case 'Total de goles':
        return switch (selection.selection) {
          'Mas de 2.5' => total > 2,
          'Menos de 2.5' => total < 3,
          _ => null,
        };

      case 'Ambos marcan':
        final both = home > 0 && away > 0;

        return switch (selection.selection) {
          'Si' => both,
          'No' => !both,
          _ => null,
        };

      case 'Doble oportunidad':
        return switch (selection.selection) {
          '1X' => home >= away,
          'X2' => away >= home,
          '12' => home != away,
          _ => null,
        };

      case 'Primer tiempo':
        final goals = engine
            .events(match)
            .where(
              (event) =>
                  event.type == MatchEventType.goal && event.minute <= 45,
            )
            .length;

        return switch (selection.selection) {
          'Mas de 0.5 goles' => goals > 0,
          'Menos de 0.5 goles' => goals == 0,
          _ => null,
        };

      case 'Corners':
        final corners = engine
            .statistics(match)
            .firstWhere((stat) => stat.name == 'Corners');

        final totalCorners = corners.homeValue + corners.awayValue;

        return switch (selection.selection) {
          'Mas de 9.5' => totalCorners > 9,
          'Menos de 9.5' => totalCorners < 10,
          _ => null,
        };

      default:
        return null;
    }
  }

  PredictionStatus evaluate(Prediction prediction, DateTime now) {
    if (prediction.status != PredictionStatus.pending) {
      return prediction.status;
    }

    final matches = prediction.selections
        .map((s) => engine.findMatch(s.matchId, now))
        .toList();

    if (matches.any((match) => match == null)) {
      return PredictionStatus.cancelled;
    }

    if (matches.any((match) => match!.status != MatchStatus.finished)) {
      return PredictionStatus.pending;
    }

    final results = prediction.selections
        .map((s) => evaluateSelection(s, now))
        .toList();

    if (results.any((result) => result == null)) {
      return PredictionStatus.cancelled;
    }

    return results.every((result) => result == true)
        ? PredictionStatus.won
        : PredictionStatus.lost;
  }
}
