import 'package:material_ui/material_ui.dart';

import '../../domain/football_player.dart';
import '../../domain/team_lineup.dart';

class FootballPitch extends StatelessWidget {
  final TeamLineup lineup;
  final ValueChanged<FootballPlayer> onPlayerTap;
  const FootballPitch({
    super.key,
    required this.lineup,
    required this.onPlayerTap,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: const Color(0xFF174C32),
        borderRadius: BorderRadius.circular(12),
      ),
      child: CustomPaint(
        painter: _PitchPainter(),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [for (var row = 4; row >= 1; row--) _buildRow(row)],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(int row) {
    final players = lineup.starters
        .where((player) => player.gridRow == row)
        .toList();
    players.sort((a, b) => (a.gridColumn ?? 0).compareTo(b.gridColumn ?? 0));
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: players.map((player) {
        return Expanded(
          child: InkWell(
            onTap: () => onPlayerTap(player),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: lineup.isHomeTeam
                      ? const Color(0xFF22C55E)
                      : const Color(0xFF60A5FA),
                  foregroundColor: Colors.black,
                  child: Text('${player.number}'),
                ),
                const SizedBox(height: 4),
                Text(
                  lineup.isSimulated ? 'Jugador ${player.number}' : player.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    const margin = 8.0;
    final width = size.width;
    final height = size.height;
    canvas.drawRect(
      Rect.fromLTRB(margin, margin, width - margin, height - margin),
      paint,
    );
    canvas.drawLine(
      Offset(margin, height / 2),
      Offset(width - margin, height / 2),
      paint,
    );
    canvas.drawCircle(Offset(width / 2, height / 2), width * 0.13, paint);
    canvas.drawRect(
      Rect.fromLTWH(width * 0.25, margin, width * 0.5, 60),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(width * 0.25, height - margin - 60, width * 0.5, 60),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
