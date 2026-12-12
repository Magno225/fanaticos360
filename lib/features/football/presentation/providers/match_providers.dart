import '../../../../core/config/app_config.dart';
import 'football_api_provider.dart';
import '../../data/api_match_repository.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock_match_repository.dart';
import '../../domain/football_match.dart';
import '../../domain/match_repository.dart';

final matchRepositoryProvider = Provider<MatchRepository>(
  (ref) => AppConfig.realDataEnabled
      ? ApiMatchRepository(ref.watch(footballApiProvider))
      : MockMatchRepository(),
);

final matchesProvider = FutureProvider.family<List<FootballMatch>, String>((
  ref,
  competitionId,
) {
  final repository = ref.watch(matchRepositoryProvider);
  return repository.getMatches(competitionId);
});
