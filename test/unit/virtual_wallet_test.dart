import 'package:flutter_test/flutter_test.dart';
import 'package:fanaticos360/features/predictions/domain/prediction.dart';
import 'package:fanaticos360/features/predictions/domain/prediction_selection.dart';
import 'package:fanaticos360/features/predictions/domain/virtual_wallet.dart';

void main() {
  Prediction createPrediction({int stake = 10000}) {
    return Prediction(
      id: 'test-1',
      selections: const [
        PredictionSelection(
          matchId: 'match-1',
          matchName: 'Equipo A vs Equipo B',
          market: 'Resultado 1X2',
          selection: 'Equipo A',
          odds: 2.0,
        ),
      ],
      stake: stake,
      createdAt: DateTime(2026, 12, 11),
    );
  }

  test('Initial virtual balance', () {
    expect(VirtualWallet().balance, 1000000);
  });
  test('Registration deducts credits', () {
    final wallet = VirtualWallet().register(createPrediction());
    expect(wallet.balance, 990000);
    expect(wallet.history.length, 1);
  });
  test('Correct prediction credits total return', () {
    final wallet = VirtualWallet().register(createPrediction());
    final updated = wallet.settle('test-1', PredictionStatus.won);
    expect(updated.balance, 1010000);
    expect(updated.history.first.status, PredictionStatus.won);
  });
  test('Incorrect prediction does not credit balance', () {
    final wallet = VirtualWallet().register(createPrediction());
    final updated = wallet.settle('test-1', PredictionStatus.lost);
    expect(updated.balance, 990000);
  });
  test('Cancelled prediction refunds credits', () {
    final wallet = VirtualWallet().register(createPrediction());
    final updated = wallet.settle('test-1', PredictionStatus.cancelled);
    expect(updated.balance, 1000000);
  });
  test('Duplicate settlement is rejected', () {
    final wallet = VirtualWallet()
        .register(createPrediction())
        .settle('test-1', PredictionStatus.won);
    expect(
      () => wallet.settle('test-1', PredictionStatus.won),
      throwsStateError,
    );
  });
  test('Insufficient balance is rejected', () {
    expect(
      () => VirtualWallet().register(createPrediction(stake: 1000001)),
      throwsStateError,
    );
  });
  test('Unknown prediction is rejected', () {
    expect(
      () => VirtualWallet().settle('unknown', PredictionStatus.won),
      throwsStateError,
    );
  });
  test('Pending is not a valid settlement result', () {
    final wallet = VirtualWallet().register(createPrediction());
    expect(
      () => wallet.settle('test-1', PredictionStatus.pending),
      throwsArgumentError,
    );
  });
  test('Wallet serialization preserves settlement', () {
    final wallet = VirtualWallet()
        .register(createPrediction())
        .settle('test-1', PredictionStatus.won);
    final restored = VirtualWallet.fromJson(wallet.toJson());
    expect(restored.balance, wallet.balance);
    expect(restored.history.first.status, PredictionStatus.won);
  });
}
