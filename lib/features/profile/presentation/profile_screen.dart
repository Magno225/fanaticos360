import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import '../../../core/config/app_config.dart';
import '../../predictions/domain/prediction.dart';
import '../../predictions/presentation/providers/wallet_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String _name = 'Fanatico';
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _name = prefs.getString('profile_name') ?? 'Fanatico';
    });
  }

  Future<void> _editName() async {
    var draft = _name;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar perfil'),
        content: TextFormField(
          initialValue: _name,
          maxLength: 30,
          onChanged: (value) => draft = value,
          decoration: const InputDecoration(labelText: 'Nombre de usuario'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (draft.trim().isNotEmpty) {
                Navigator.pop(dialogContext, draft.trim());
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString('profile_name', result);
    if (!mounted) return;
    if (saved) {
      setState(() => _name = result);
    }
  }

  Future<void> _settle(String id, PredictionStatus result) async {
    if (_busy || AppConfig.realDataEnabled) return;
    setState(() => _busy = true);
    try {
      await ref.read(walletProvider.notifier).settle(id, result);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo resolver la prediccion')),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Widget _metric(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(label),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final format = NumberFormat.decimalPattern('es_CO');
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: wallet.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(walletProvider),
            child: const Text('Reintentar'),
          ),
        ),
        data: (data) {
          final history = data.history;
          final won = history
              .where((p) => p.status == PredictionStatus.won)
              .length;
          final lost = history
              .where((p) => p.status == PredictionStatus.lost)
              .length;
          final pending = history
              .where((p) => p.status == PredictionStatus.pending)
              .toList();
          final cancelled = history
              .where((p) => p.status == PredictionStatus.cancelled)
              .length;
          final effectiveness = won + lost == 0
              ? 0.0
              : won * 100 / (won + lost);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const CircleAvatar(
                radius: 42,
                child: Icon(Icons.person, size: 48),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  _name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: _editName,
                child: const Text('Editar nombre'),
              ),
              _metric('Creditos virtuales', format.format(data.balance)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _metric('Predicciones', '${history.length}')),
                  Expanded(
                    child: _metric(
                      'Efectividad',
                      '${effectiveness.toStringAsFixed(1)}%',
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(child: _metric('Acertadas', '$won')),
                  Expanded(child: _metric('Fallidas', '$lost')),
                ],
              ),
              Row(
                children: [
                  Expanded(child: _metric('Pendientes', '${pending.length}')),
                  Expanded(child: _metric('Canceladas', '$cancelled')),
                ],
              ),
              if (!AppConfig.realDataEnabled) ...[
                const SizedBox(height: 24),
                const Text(
                  'Panel de demostracion',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Resultados manuales de prueba. '
                    'No representan resultados deportivos reales.',
                  ),
                ),
                if (pending.isEmpty)
                  const Text('No hay predicciones pendientes'),
                for (final prediction in pending)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prediction.isCombined
                                ? 'Prediccion combinada'
                                : 'Prediccion simple',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          for (final selection in prediction.selections)
                            Text(
                              '${selection.matchName}: '
                              '${selection.selection}',
                            ),
                          const SizedBox(height: 8),
                          Text(
                            'Creditos: '
                            '${format.format(prediction.stake)}',
                          ),
                          Text(
                            'Retorno: '
                            '${format.format(prediction.potentialReturn)}',
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => _settle(
                                        prediction.id,
                                        PredictionStatus.won,
                                      ),
                                child: const Text('Acertada'),
                              ),
                              TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => _settle(
                                        prediction.id,
                                        PredictionStatus.lost,
                                      ),
                                child: const Text('Fallida'),
                              ),
                              TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => _settle(
                                        prediction.id,
                                        PredictionStatus.cancelled,
                                      ),
                                child: const Text('Cancelar'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
