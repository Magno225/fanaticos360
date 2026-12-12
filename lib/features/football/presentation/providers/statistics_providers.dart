import '../../../../core/config/app_config.dart';
import 'football_api_provider.dart';
import '../../data/api_statistics_repository.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock_statistics_repository.dart';
import '../../domain/football_match.dart';
import '../../domain/match_statistics.dart';
import '../../domain/statistics_repository.dart';

final statisticsRepositoryProvider = Provider<StatisticsRepository>(
  (ref) => AppConfig.realDataEnabled
      ? ApiStatisticsRepository(ref.watch(footballApiProvider))
      : MockStatisticsRepository(),
);

final matchStatisticsProvider = FutureProvider.autoDispose
    .family<List<MatchStatistic>, FootballMatch>((ref, match) {
      final repository = ref.watch(statisticsRepositoryProvider);

      return repository.getStatistics(match);
    });
