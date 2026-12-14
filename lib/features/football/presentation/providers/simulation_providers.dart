import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../simulation/simulation_engine.dart';

final simulationEngineProvider = Provider<SimulationEngine>(
  (ref) => SimulationEngine(),
);

final simulationClockProvider = StreamProvider.autoDispose<DateTime>((
  ref,
) async* {
  yield DateTime.now();

  yield* Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});
