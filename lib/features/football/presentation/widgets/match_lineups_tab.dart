import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/football_match.dart';
import '../../domain/football_player.dart';
import '../../domain/match_status.dart';
import '../providers/lineup_providers.dart';
import 'football_pitch.dart';
import 'player_statistics_sheet.dart';

class MatchLineupsTab extends ConsumerStatefulWidget {
  final FootballMatch match;
  const MatchLineupsTab({super.key, required this.match});
  @override
  ConsumerState<MatchLineupsTab> createState() => _MatchLineupsTabState();
}

class _MatchLineupsTabState extends ConsumerState<MatchLineupsTab> {
  bool showHome = true;
  @override
  Widget build(BuildContext context) {
    if (widget.match.status == MatchStatus.scheduled) {
      return const Center(child: Text('Alineaciones no disponibles todavia'));
    }
    final lineups = ref.watch(matchLineupsProvider(widget.match));
    return lineups.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(matchLineupsProvider(widget.match)),
          child: const Text('Error al cargar. Reintentar'),
        ),
      ),
      data: (items) {
        final filtered = items.where((item) => item.isHomeTeam == showHome);
        if (filtered.isEmpty) {
          return const Center(child: Text('No hay alineaciones disponibles'));
        }
        final lineup = filtered.first;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(widget.match.homeTeam),
                  selected: showHome,
                  onSelected: (_) {
                    setState(() => showHome = true);
                  },
                ),
                ChoiceChip(
                  label: Text(widget.match.awayTeam),
                  selected: !showHome,
                  onSelected: (_) {
                    setState(() => showHome = false);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${lineup.teamName} - ${lineup.formation}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(lineup.coachName),
            const SizedBox(height: 12),
            FootballPitch(lineup: lineup, onPlayerTap: _showPlayer),
            const SizedBox(height: 20),
            const Text(
              'Suplentes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            for (final player in lineup.substitutes)
              ListTile(
                leading: CircleAvatar(child: Text('${player.number}')),
                title: Text(player.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPlayer(player),
              ),
          ],
        );
      },
    );
  }

  void _showPlayer(FootballPlayer player) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SingleChildScrollView(
        child: PlayerStatisticsSheet(match: widget.match, player: player),
      ),
    );
  }
}
