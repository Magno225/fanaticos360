import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/football/data/competition_catalog.dart';
import '../../features/football/presentation/competition_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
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
    ],
  );
}
