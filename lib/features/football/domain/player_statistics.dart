class PlayerStatistics {
  final String playerId;
  final String matchId;
  final int? minutesPlayed;
  final double? rating;
  final int? goals;
  final int? assists;
  final int? totalShots;
  final int? shotsOnTarget;
  final int? totalPasses;
  final int? accuratePasses;
  final int? tackles;
  final int? saves;
  final int? foulsCommitted;
  final int? yellowCards;
  final int? redCards;
  final bool isSimulated;
  const PlayerStatistics({
    required this.playerId,
    required this.matchId,
    required this.isSimulated,
    this.minutesPlayed,
    this.rating,
    this.goals,
    this.assists,
    this.totalShots,
    this.shotsOnTarget,
    this.totalPasses,
    this.accuratePasses,
    this.tackles,
    this.saves,
    this.foulsCommitted,
    this.yellowCards,
    this.redCards,
  });
}
