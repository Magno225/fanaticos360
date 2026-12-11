class MatchStatistic {
  final String name;
  final int homeValue;
  final int awayValue;
  final String suffix;

  const MatchStatistic({
    required this.name,
    required this.homeValue,
    required this.awayValue,
    this.suffix = '',
  });
}
