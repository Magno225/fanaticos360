import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/football_api.dart';

final footballApiProvider = Provider<FootballApi>((ref) {
  final api = FootballApi();
  ref.onDispose(api.dispose);
  return api;
});
