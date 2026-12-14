import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_theme.dart';
import '../predictions/presentation/providers/wallet_provider.dart';
import '../football/data/competition_catalog.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    final competitions = CompetitionCatalog.competitions;

    return Scaffold(
      appBar: AppBar(
        title: const Text.rich(
          TextSpan(
            text: 'FANATICOS ',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
            children: [
              TextSpan(
                text: '360',
                style: TextStyle(color: AppTheme.primary),
              ),
            ],
          ),
        ),
        leading: const Icon(
          Icons.emoji_events_outlined,
          color: AppTheme.primary,
        ),
        actions: [
          IconButton(
            tooltip: 'Perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'CENTRO DE SIMULACION DEPORTIVA',
              style: TextStyle(
                color: AppTheme.muted,
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1C2533), Color(0xFF142C25)],
                ),
                border: Border.all(color: AppTheme.container),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Saldo virtual disponible',
                          style: TextStyle(color: AppTheme.muted),
                        ),
                      ),
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        color: AppTheme.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    wallet.when(
                      data: (w) =>
                          NumberFormat.decimalPattern('es_CO')
                              .format(w.balance),
                      loading: () => 'Cargando...',
                      error: (e, s) => 'No disponible',
                    ),
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'CREDITOS VIRTUALES',
                    style: TextStyle(
                      color: AppTheme.muted,
                      fontSize: 11,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  TextButton.icon(
                    onPressed: () => context.push('/profile'),
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Anadir creditos'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Simulacion sin dinero real',
              style: TextStyle(color: AppTheme.muted, fontSize: 12),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Competiciones',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${competitions.length} ligas',
                  style: const TextStyle(color: AppTheme.muted),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (final competition in competitions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.push('/football/${competition.id}'),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppTheme.container,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.sports_soccer,
                              color: AppTheme.foreground,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  competition.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  competition.country,
                                  style: const TextStyle(
                                    color: AppTheme.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AppTheme.muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.surface,
        selectedIndex: 0,
        indicatorColor: AppTheme.container,
        onDestinationSelected: (index) {
          if (index == 1) {
            context.push('/predictions');
          } else if (index == 2) {
            context.push('/profile');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppTheme.primary),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long),
            label: 'Predicciones',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
