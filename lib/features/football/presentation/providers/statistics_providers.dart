import '../../../../core/config/app_config.dart';
import 'football_api_provider.dart';
import '../../data/api_statistics_repository.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../simulation/simulation_repositories.dart';
import 'simulation_providers.dart';
import '../../domain/football_match.dart';
import '../../domain/match_statistics.dart';
import '../../domain/statistics_repository.dart';

final statisticsRepositoryProvider = Provider<StatisticsRepository>(
  (ref) => AppConfig.realDataEnabled
      ? ApiStatisticsRepository(ref.watch(footballApiProvider))
      : SimulatedStatisticsRepository(ref.watch(simulationEngineProvider)),
);

final matchStatisticsProvider = FutureProvider.autoDispose
    .family<List<MatchStatistic>, FootballMatch>((ref, match) {
      if (!AppConfig.realDataEnabled) {
        ref.watch(simulationClockProvider);
      }

      final repository = ref.watch(statisticsRepositoryProvider);

      return repository.getStatistics(match);
    });
