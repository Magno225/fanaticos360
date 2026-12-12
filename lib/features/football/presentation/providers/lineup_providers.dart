import '../../../../core/config/app_config.dart';
import 'football_api_provider.dart';
import '../../data/api_lineup_repository.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock_lineup_repository.dart';
import '../../domain/football_match.dart';
import '../../domain/lineup_repository.dart';
import '../../domain/player_statistics.dart';
import '../../domain/team_lineup.dart';
import 'events_providers.dart';

final lineupRepositoryProvider = Provider<LineupRepository>((ref) {
  if (AppConfig.realDataEnabled) {
    return ApiLineupRepository(ref.watch(footballApiProvider));
  }
  final eventsRepository = ref.watch(eventsRepositoryProvider);
  return MockLineupRepository(eventsRepository);
});
final matchLineupsProvider = FutureProvider.autoDispose
    .family<List<TeamLineup>, FootballMatch>((ref, match) {
      final repository = ref.watch(lineupRepositoryProvider);
      return repository.getLineups(match);
    });
final playerStatisticsProvider = FutureProvider.autoDispose
    .family<PlayerStatistics?, (FootballMatch, String)>((ref, args) {
      final repository = ref.watch(lineupRepositoryProvider);
      return repository.getPlayerStatistics(args.$1, args.$2);
    });
