import 'prediction_selection.dart';

enum PredictionStatus { pending, won, lost, cancelled }

class Prediction {
  final String id;
  final List<PredictionSelection> selections;
  final int stake;
  final DateTime createdAt;
  final PredictionStatus status;
  Prediction({
    required this.id,
    required List<PredictionSelection> selections,
    required this.stake,
    required this.createdAt,
    this.status = PredictionStatus.pending,
  }) : selections = List.unmodifiable(selections) {
    if (selections.isEmpty || stake <= 0) {
      throw ArgumentError('Invalid prediction');
    }
    if (selections.any((s) => !s.odds.isFinite || s.odds < 1)) {
      throw ArgumentError('Invalid simulated odds');
    }
    if (!totalOdds.isFinite || !(stake * totalOdds).isFinite) {
      throw ArgumentError('Invalid potential return');
    }
  }
  Prediction withStatus(PredictionStatus newStatus) {
    return Prediction(
      id: id,
      selections: selections,
      stake: stake,
      createdAt: createdAt,
      status: newStatus,
    );
  }

  bool get isCombined => selections.length > 1;
  double get totalOdds =>
      selections.fold(1.0, (total, selection) => total * selection.odds);
  int get potentialReturn => (stake * totalOdds).floor();
  int get potentialProfit => potentialReturn - stake;
  Map<String, dynamic> toJson() => {
    'id': id,
    'selections': selections.map((s) => s.toJson()).toList(),
    'stake': stake,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
  };
  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      id: json['id'] as String,
      selections: (json['selections'] as List)
          .map(
            (s) => PredictionSelection.fromJson(
              Map<String, dynamic>.from(s as Map),
            ),
          )
          .toList(),
      stake: json['stake'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: PredictionStatus.values.byName(json['status'] as String),
    );
  }
}
