import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import 'wallet_provider.dart';

final settlementServiceProvider = Provider<void>((ref) {
  if (AppConfig.realDataEnabled) return;

  ref.watch(walletProvider.notifier);

  Future<void> process() async {
    try {
      await ref.read(walletProvider.notifier).settlePending();
    } catch (_) {
      // Retry on the next cycle if persistence fails.
    }
  }

  final timer = Timer.periodic(
    const Duration(seconds: 5),
    (_) => unawaited(process()),
  );

  ref.onDispose(timer.cancel);
});
