import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../football/data/competition_catalog.dart';
import '../../shared/widgets/competition_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final competitions = CompetitionCatalog.competitions;

    return Scaffold(
      appBar: AppBar(title: const Text('Fanáticos 360')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1C2921),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saldo virtual inicial'),
                  SizedBox(height: 8),
                  Text(
                    '1.000.000',
                    style: TextStyle(
                      color: Color(0xFF22C55E),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('Créditos virtuales - Demostración'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Competiciones',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...competitions.map(
              (competition) => CompetitionCard(
                competition: competition,
                onTap: () {
                  context.push('/football/${competition.id}');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
