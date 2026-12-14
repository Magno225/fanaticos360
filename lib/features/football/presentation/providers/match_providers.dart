import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../data/api_match_repository.dart';
import '../../domain/football_match.dart';
import '../../domain/match_repository.dart';
import '../../simulation/simulation_repositories.dart';

import 'football_api_provider.dart';
import 'simulation_providers.dart';

final matchRepositoryProvider = Provider<MatchRepository>(
  (ref) => AppConfig.realDataEnabled
      ? ApiMatchRepository(ref.watch(footballApiProvider))
      : SimulatedMatchRepository(ref.watch(simulationEngineProvider)),
);

final matchesProvider = FutureProvider.autoDispose
    .family<List<FootballMatch>, String>((ref, competitionId) {
      if (!AppConfig.realDataEnabled) {
        ref.watch(simulationClockProvider);
      }

      final repository = ref.watch(matchRepositoryProvider);

      return repository.getMatches(competitionId);
    });
