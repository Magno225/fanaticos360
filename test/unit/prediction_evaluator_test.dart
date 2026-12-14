import 'package:flutter_test/flutter_test.dart';

import 'package:fanaticos360/features/football/simulation/simulation_engine.dart';
import 'package:fanaticos360/features/predictions/domain/prediction.dart';
import 'package:fanaticos360/features/predictions/domain/prediction_selection.dart';
import 'package:fanaticos360/features/predictions/domain/prediction_markets.dart';
import 'package:fanaticos360/features/predictions/domain/prediction_evaluator.dart';
import 'package:fanaticos360/features/predictions/domain/virtual_wallet.dart';

void main() {
  final engine = SimulationEngine();
  final evaluator = PredictionEvaluator(engine);

  final start = DateTime.fromMillisecondsSinceEpoch(
    420000 * 1000000,
    isUtc: true,
  );

  final match = engine.matches('39', start).first;
  final end = match.kickoff.add(const Duration(minutes: 5));
  final options = PredictionMarkets.forMatch(match);

  Prediction ticket(List<PredictionSelection> selections) {
    return Prediction(
      id: 'test-prediction',
      selections: selections,
      stake: 10000,
      createdAt: start,
    );
  }

  test('Allows predictions before kickoff', () {
    expect(evaluator.canRegister(ticket([options.first]), start), isTrue);
  });

  test('Rejects predictions after kickoff', () {
    expect(
      evaluator.canRegister(ticket([options.first]), match.kickoff),
      isFalse,
    );
  });

  test('Keeps unfinished predictions pending', () {
    expect(
      evaluator.evaluate(ticket([options.first]), start),
      PredictionStatus.pending,
    );
  });

  test('Evaluates all available market options', () {
    for (final option in options) {
      expect(evaluator.evaluateSelection(option, end), isNotNull);
    }
  });

  test('Exactly one 1X2 option wins', () {
    final winners = options
        .where((s) => s.market == 'Resultado 1X2')
        .where((s) => evaluator.evaluateSelection(s, end) == true);

    expect(winners.length, 1);
  });

  test('Complementary markets have opposite results', () {
    for (final market in [
      'Total de goles',
      'Ambos marcan',
      'Primer tiempo',
      'Corners',
    ]) {
      final winners = options
          .where((s) => s.market == market)
          .where((s) => evaluator.evaluateSelection(s, end) == true);

      expect(winners.length, 1);
    }
  });

  test('Winning prediction credits the wallet', () {
    final winner = options.firstWhere(
      (s) => evaluator.evaluateSelection(s, end) == true,
    );

    final prediction = ticket([winner]);

    final wallet = VirtualWallet().register(prediction);

    final result = evaluator.evaluate(prediction, end);

    expect(result, PredictionStatus.won);

    final updated = wallet.settle(prediction.id, result);

    expect(updated.balance, 990000 + prediction.potentialReturn);
  });

  test('Losing prediction does not credit the wallet', () {
    final loser = options.firstWhere(
      (s) => evaluator.evaluateSelection(s, end) == false,
    );

    final prediction = ticket([loser]);
    final wallet = VirtualWallet().register(prediction);

    final result = evaluator.evaluate(prediction, end);

    expect(result, PredictionStatus.lost);

    expect(wallet.settle(prediction.id, result).balance, 990000);
  });

  test('Combined prediction waits for all matches', () {
    final futureMatch = engine
        .matches('39', start, round: engine.roundAt(start) + 1)
        .first;

    final prediction = ticket([
      options.first,
      PredictionMarkets.forMatch(futureMatch).first,
    ]);

    expect(evaluator.evaluate(prediction, end), PredictionStatus.pending);
  });

  test('Legacy predictions are cancelled and refunded', () {
    final prediction = ticket([
      const PredictionSelection(
        matchId: '39-3',
        matchName: 'Legacy match',
        market: 'Resultado 1X2',
        selection: 'Empate',
        odds: 3.2,
      ),
    ]);

    final wallet = VirtualWallet().register(prediction);
    final result = evaluator.evaluate(prediction, end);

    expect(result, PredictionStatus.cancelled);

    expect(wallet.settle(prediction.id, result).balance, 1000000);
  });
}
