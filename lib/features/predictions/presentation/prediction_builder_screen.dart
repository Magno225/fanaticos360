import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../domain/prediction.dart';
import 'providers/selection_provider.dart';
import 'providers/wallet_provider.dart';

class PredictionBuilderScreen extends ConsumerStatefulWidget {
  const PredictionBuilderScreen({super.key});
  @override
  ConsumerState<PredictionBuilderScreen> createState() =>
      _PredictionBuilderScreenState();
}

class _PredictionBuilderScreenState
    extends ConsumerState<PredictionBuilderScreen> {
  final _amount = TextEditingController(text: '10000');
  bool _saving = false;
  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selections = ref.watch(selectionProvider);
    final wallet = ref.watch(walletProvider);
    final balance = wallet.asData?.value.balance;
    final format = NumberFormat.decimalPattern('es_CO');
    final stake = int.tryParse(_amount.text) ?? 0;
    final odds = selections.fold<double>(1, (total, s) => total * s.odds);
    final validReturn =
        odds.isFinite &&
        (stake * odds).isFinite &&
        stake * odds <= 9007199254740991;
    final potentialReturn = stake > 0 && validReturn && selections.isNotEmpty
        ? (stake * odds).floor()
        : 0;
    final canConfirm =
        !_saving &&
        selections.isNotEmpty &&
        balance != null &&
        stake > 0 &&
        stake <= balance &&
        validReturn;
    return Scaffold(
      appBar: AppBar(title: const Text('Mi prediccion')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            selections.length > 1
                ? 'Prediccion combinada'
                : 'Prediccion simple',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Simulacion sin valor monetario'),
          const SizedBox(height: 16),
          if (selections.isEmpty) const Text('No tienes selecciones'),
          for (final selection in selections)
            Card(
              child: ListTile(
                title: Text(selection.matchName),
                subtitle: Text('${selection.market}\n${selection.selection}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(selection.odds.toStringAsFixed(2)),
                    IconButton(
                      onPressed: _saving
                          ? null
                          : () => ref
                                .read(selectionProvider.notifier)
                                .remove(selection.matchId),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            balance == null
                ? 'Saldo no disponible'
                : 'Saldo: ${format.format(balance)} creditos',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            enabled: !_saving,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Creditos virtuales',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Cuota total: ${odds.toStringAsFixed(2)}'),
                  const SizedBox(height: 12),
                  const Text('Retorno virtual posible'),
                  Text(
                    format.format(potentialReturn),
                    style: const TextStyle(
                      fontSize: 28,
                      color: Color(0xFF22C55E),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Beneficio posible: '
                    '${format.format(potentialReturn > 0 ? potentialReturn - stake : 0)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _saving ? null : () => context.go('/'),
            child: const Text('Agregar otro partido'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: canConfirm
                ? () async {
                    setState(() => _saving = true);
                    try {
                      final prediction = Prediction(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        selections: selections,
                        stake: stake,
                        createdAt: DateTime.now(),
                      );
                      await ref
                          .read(walletProvider.notifier)
                          .register(prediction);
                      ref.read(selectionProvider.notifier).clear();
                      if (!mounted || !context.mounted) return;
                      context.go('/predictions');
                    } catch (_) {
                      if (!mounted || !context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No se pudo registrar la prediccion'),
                        ),
                      );
                    } finally {
                      if (mounted) {
                        setState(() => _saving = false);
                      }
                    }
                  }
                : null,
            child: Text(_saving ? 'Guardando...' : 'Confirmar prediccion'),
          ),
        ],
      ),
    );
  }
}
