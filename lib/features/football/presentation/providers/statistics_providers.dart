import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock_statistics_repository.dart';
import '../../domain/football_match.dart';
import '../../domain/match_statistics.dart';
import '../../domain/statistics_repository.dart';

final statisticsRepositoryProvider = Provider<StatisticsRepository>(
  (ref) => MockStatisticsRepository(),
);

final matchStatisticsProvider = FutureProvider.autoDispose
    .family<List<MatchStatistic>, FootballMatch>((ref, match) {
      final repository = ref.watch(statisticsRepositoryProvider);

      return repository.getStatistics(match);
    });
