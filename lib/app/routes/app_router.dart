import '../../features/profile/presentation/profile_screen.dart';
import '../../features/predictions/presentation/markets_screen.dart';
import '../../features/predictions/presentation/prediction_builder_screen.dart';
import '../../features/predictions/presentation/predictions_screen.dart';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/football/data/competition_catalog.dart';
import '../../features/football/domain/football_match.dart';
import '../../features/football/presentation/competition_screen.dart';
import '../../features/football/presentation/match_detail_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/prediction-builder',
        builder: (context, state) => const PredictionBuilderScreen(),
      ),
      GoRoute(
        path: '/markets',
        builder: (context, state) {
          final match = state.extra;
          if (match is! FootballMatch) {
            return const Scaffold(
              body: Center(child: Text('Partido no disponible')),
            );
          }
          return MarketsScreen(match: match);
        },
      ),
      GoRoute(
        path: '/predictions',
        name: 'predictions',
        builder: (context, state) => const PredictionsScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/football/:id',
        name: 'competition',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';

          final competition = CompetitionCatalog.findById(id);

          if (competition == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Error')),
              body: const Center(child: Text('Competición no encontrada')),
            );
          }

          return CompetitionScreen(competition: competition);
        },
      ),
      GoRoute(
        path: '/match/:id',
        name: 'match-detail',
        builder: (context, state) {
          final match = state.extra;

          if (match is! FootballMatch ||
              match.id != state.pathParameters['id']) {
            return Scaffold(
              appBar: AppBar(title: const Text('Error')),
              body: const Center(child: Text('Partido no disponible')),
            );
          }

          return MatchDetailScreen(match: match);
        },
      ),
    ],
  );
}
