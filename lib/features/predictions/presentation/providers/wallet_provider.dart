import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/wallet_repository.dart';
import '../../domain/prediction.dart';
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

  Future<void> register(Prediction prediction) async {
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
