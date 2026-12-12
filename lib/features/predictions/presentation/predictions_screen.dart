import '../../profile/presentation/profile_screen.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../domain/prediction.dart';
import 'providers/wallet_provider.dart';

class PredictionsScreen extends ConsumerWidget {
  const PredictionsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    final format = NumberFormat.decimalPattern('es_CO');
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Regresar',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
        title: const Text('Mis predicciones'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Mi perfil',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: wallet.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(walletProvider),
            child: const Text('Reintentar'),
          ),
        ),
        data: (data) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text('Saldo virtual'),
                    const SizedBox(height: 8),
                    Text(
                      format.format(data.balance),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF22C55E),
                      ),
                    ),
                    const Text('Creditos virtuales'),
                    const SizedBox(height: 8),
                    const Text(
                      'Sin valor monetario',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Historial de predicciones',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (data.history.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Aun no tienes predicciones')),
              ),
            for (final prediction in data.history)
              Card(
                child: ListTile(
                  title: Text(
                    prediction.isCombined
                        ? 'Prediccion combinada'
                        : 'Prediccion simple',
                  ),
                  subtitle: Text(
                    '${prediction.selections.length} selecciones'
                    '\nCreditos: ${format.format(prediction.stake)}'
                    '\nRetorno posible: ${format.format(prediction.potentialReturn)}',
                  ),
                  trailing: Text(_status(prediction.status)),
                  isThreeLine: true,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _status(PredictionStatus status) {
    return switch (status) {
      PredictionStatus.pending => 'Pendiente',
      PredictionStatus.won => 'Acertada',
      PredictionStatus.lost => 'Fallida',
      PredictionStatus.cancelled => 'Cancelada',
    };
  }
}
