class PredictionSelection {
  final String matchId;
  final String matchName;
  final String market;
  final String selection;
  final double odds;
  const PredictionSelection({
    required this.matchId,
    required this.matchName,
    required this.market,
    required this.selection,
    required this.odds,
  });
  Map<String, dynamic> toJson() => {
    'matchId': matchId,
    'matchName': matchName,
    'market': market,
    'selection': selection,
    'odds': odds,
  };
  factory PredictionSelection.fromJson(Map<String, dynamic> json) {
    return PredictionSelection(
      matchId: json['matchId'] as String,
      matchName: json['matchName'] as String,
      market: json['market'] as String,
      selection: json['selection'] as String,
      odds: (json['odds'] as num).toDouble(),
    );
  }
}
