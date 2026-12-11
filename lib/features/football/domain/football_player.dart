import 'player_position.dart';

class FootballPlayer {
  final String id;
  final String name;
  final int number;
  final PlayerPosition position;
  final bool isStarter;
  final bool isCaptain;
  final int? gridRow;
  final int? gridColumn;
  final String? photoUrl;
  const FootballPlayer({
    required this.id,
    required this.name,
    required this.number,
    required this.position,
    required this.isStarter,
    this.isCaptain = false,
    this.gridRow,
    this.gridColumn,
    this.photoUrl,
  });
}
