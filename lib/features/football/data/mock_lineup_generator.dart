import '../domain/football_match.dart';
import '../domain/football_player.dart';
import '../domain/player_position.dart';
import '../domain/team_lineup.dart';

class MockLineupGenerator {
  TeamLineup generate(FootballMatch match, bool isHome) {
    final side = isHome ? 'local' : 'visitante';
    final team = isHome ? match.homeTeam : match.awayTeam;
    final rows = isHome
        ? [
            [1],
            [3, 4, 5, 2],
            [7, 6, 8],
            [11, 9, 10],
          ]
        : [
            [1],
            [3, 4, 5, 2],
            [7, 6, 8, 10],
            [9, 11],
          ];
    final starters = <FootballPlayer>[];
    for (var row = 0; row < rows.length; row++) {
      for (var column = 0; column < rows[row].length; column++) {
        final number = rows[row][column];
        starters.add(
          FootballPlayer(
            id: '${match.id}-$side-$number',
            name: 'Jugador $side $number',
            number: number,
            position: PlayerPosition.values[row],
            isStarter: true,
            isCaptain: number == 4,
            gridRow: row + 1,
            gridColumn: column + 1,
          ),
        );
      }
    }
    final substitutes = List.generate(7, (index) {
      final number = index + 12;
      return FootballPlayer(
        id: '${match.id}-$side-$number',
        name: 'Jugador $side $number',
        number: number,
        position: PlayerPosition.values[index % 4],
        isStarter: false,
      );
    });
    return TeamLineup(
      matchId: match.id,
      teamName: team,
      isHomeTeam: isHome,
      formation: isHome ? '4-3-3' : '4-4-2',
      coachName: 'Entrenador $side',
      starters: starters,
      substitutes: substitutes,
      isSimulated: true,
    );
  }
}
