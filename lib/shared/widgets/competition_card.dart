import 'package:material_ui/material_ui.dart';

import '../../features/football/domain/competition.dart';

class CompetitionCard extends StatelessWidget {
  final Competition competition;
  final VoidCallback onTap;

  const CompetitionCard({
    super.key,
    required this.competition,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF202020),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Text(competition.symbol, style: const TextStyle(fontSize: 30)),
        title: Text(
          competition.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(competition.country),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
