import 'prediction.dart';

class VirtualWallet {
  static const int initialBalance = 1000000;
  final int balance;
  final List<Prediction> history;
  VirtualWallet({
    this.balance = initialBalance,
    List<Prediction> history = const [],
  }) : history = List.unmodifiable(history);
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
