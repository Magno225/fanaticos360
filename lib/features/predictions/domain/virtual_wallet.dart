import 'prediction.dart';

class VirtualWallet {
  static const int initialBalance = 1000000;
  static const int minRecharge = 1000;
  static const int maxRecharge = 1000000;
  static const int maxRechargeBalance = 100000000;

  final int balance;
  final List<Prediction> history;
  VirtualWallet({
    this.balance = initialBalance,
    List<Prediction> history = const [],
  }) : history = List.unmodifiable(history);
  VirtualWallet recharge(int amount) {
    if (amount < minRecharge || amount > maxRecharge) {
      throw ArgumentError('Cantidad fuera de los limites');
    }

    if (balance + amount > maxRechargeBalance) {
      throw StateError('Limite de recarga alcanzado');
    }

    return VirtualWallet(balance: balance + amount, history: history);
  }

  VirtualWallet register(Prediction prediction) {
    if (prediction.stake > balance) {
      throw StateError('Saldo virtual insuficiente');
    }
    if (prediction.status != PredictionStatus.pending) {
      throw StateError('Prediccion no valida');
    }
    if (history.any((p) => p.id == prediction.id)) {
      throw StateError('Prediccion duplicada');
    }
    return VirtualWallet(
      balance: balance - prediction.stake,
      history: [prediction, ...history],
    );
  }

  VirtualWallet settle(String predictionId, PredictionStatus result) {
    if (result == PredictionStatus.pending) {
      throw ArgumentError('Resultado no valido');
    }
    final index = history.indexWhere((p) => p.id == predictionId);
    if (index == -1) {
      throw StateError('Prediccion no encontrada');
    }
    final prediction = history[index];
    if (prediction.status != PredictionStatus.pending) {
      throw StateError('Prediccion ya resuelta');
    }
    final credit = switch (result) {
      PredictionStatus.won => prediction.potentialReturn,
      PredictionStatus.lost => 0,
      PredictionStatus.cancelled => prediction.stake,
      PredictionStatus.pending => throw StateError('Resultado no valido'),
    };
    final updatedHistory = [...history];
    updatedHistory[index] = prediction.withStatus(result);
    return VirtualWallet(balance: balance + credit, history: updatedHistory);
  }

  Map<String, dynamic> toJson() => {
    'balance': balance,
    'history': history.map((p) => p.toJson()).toList(),
  };
  factory VirtualWallet.fromJson(Map<String, dynamic> json) {
    return VirtualWallet(
      balance: json['balance'] as int,
      history: (json['history'] as List)
          .map((p) => Prediction.fromJson(Map<String, dynamic>.from(p as Map)))
          .toList(),
    );
  }
}
