import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/wallet_repository.dart';
import '../../domain/prediction.dart';
import '../../domain/prediction_evaluator.dart';
import '../../../../core/config/app_config.dart';
import '../../../football/presentation/providers/simulation_providers.dart';
import '../../domain/virtual_wallet.dart';

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => WalletRepository(),
);
final walletProvider = AsyncNotifierProvider<WalletController, VirtualWallet>(
  WalletController.new,
);

class WalletController extends AsyncNotifier<VirtualWallet> {
  bool _busy = false;
  @override
  Future<VirtualWallet> build() {
    return ref.watch(walletRepositoryProvider).load();
  }

  Future<void> settle(String predictionId, PredictionStatus result) async {
    if (_busy) {
      throw StateError('Operacion en curso');
    }
    final current = state.asData?.value;
    if (current == null) {
      throw StateError('Billetera no disponible');
    }
    _busy = true;
    try {
      final updated = current.settle(predictionId, result);
      await ref.read(walletRepositoryProvider).save(updated);
      state = AsyncData(updated);
    } finally {
      _busy = false;
    }
  }

  Future<void> recharge(int amount) async {
    if (_busy) {
      throw StateError('Operacion en curso');
    }

    final current = state.asData?.value;

    if (current == null) {
      throw StateError('Billetera no disponible');
    }

    _busy = true;

    try {
      final updated = current.recharge(amount);

      await ref.read(walletRepositoryProvider).save(updated);

      state = AsyncData(updated);
    } finally {
      _busy = false;
    }
  }

  Future<void> settlePending() async {
    if (_busy || AppConfig.realDataEnabled) return;

    final current = state.asData?.value;

    if (current == null) return;

    _busy = true;

    try {
      final evaluator = PredictionEvaluator(ref.read(simulationEngineProvider));

      final now = DateTime.now();
      var updated = current;

      for (final prediction in current.history) {
        if (prediction.status != PredictionStatus.pending) {
          continue;
        }

        final result = evaluator.evaluate(prediction, now);

        if (result != PredictionStatus.pending) {
          updated = updated.settle(prediction.id, result);
        }
      }

      if (!identical(current, updated)) {
        await ref.read(walletRepositoryProvider).save(updated);
        state = AsyncData(updated);
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> register(Prediction prediction) async {
    if (!AppConfig.realDataEnabled) {
      final evaluator = PredictionEvaluator(ref.read(simulationEngineProvider));

      if (!evaluator.canRegister(prediction, DateTime.now())) {
        throw StateError('Uno o mas partidos ya comenzaron');
      }
    }
    if (_busy) {
      throw StateError('Operacion en curso');
    }
    final current = state.asData?.value;
    if (current == null) {
      throw StateError('Billetera no disponible');
    }
    _busy = true;
    try {
      final updated = current.register(prediction);
      await ref.read(walletRepositoryProvider).save(updated);
      state = AsyncData(updated);
    } finally {
      _busy = false;
    }
  }
}
