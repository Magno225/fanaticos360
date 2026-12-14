import 'package:fanaticos360/features/football/data/mock_match_repository.dart';
import 'package:fanaticos360/features/football/data/mock_events_repository.dart';
import 'package:fanaticos360/features/football/data/mock_statistics_repository.dart';
import 'package:fanaticos360/features/football/presentation/providers/match_providers.dart';
import 'package:fanaticos360/features/football/presentation/providers/events_providers.dart';
import 'package:fanaticos360/features/football/presentation/providers/statistics_providers.dart';
import 'package:fanaticos360/features/football/presentation/providers/simulation_providers.dart';
import 'package:fanaticos360/features/predictions/presentation/providers/settlement_service_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fanaticos360/main.dart';
import 'package:fanaticos360/features/football/presentation/widgets/match_card.dart';
import 'package:fanaticos360/features/football/presentation/widgets/statistic_row.dart';

import 'package:fanaticos360/features/football/presentation/widgets/football_pitch.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  testWidgets('Football matches, filters and details work', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchRepositoryProvider.overrideWithValue(MockMatchRepository()),
          eventsRepositoryProvider.overrideWithValue(MockEventsRepository()),
          statisticsRepositoryProvider.overrideWithValue(
            MockStatisticsRepository(),
          ),
          simulationClockProvider.overrideWith(
            (ref) => Stream.value(DateTime(2026, 12, 13)),
          ),
          settlementServiceProvider.overrideWith((ref) {}),
        ],
        child: const Fanaticos360App(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Competiciones'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('1.000.000'), findsOneWidget);

    await tester.ensureVisible(find.text('Premier League'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Premier League'));
    await tester.pumpAndSettle();

    expect(find.byType(MatchCard), findsNWidgets(3));

    await tester.tap(find.text('En directo'));
    await tester.pumpAndSettle();

    expect(find.byType(MatchCard), findsOneWidget);
    expect(find.text('Liverpool'), findsOneWidget);

    await tester.tap(find.text('Liverpool'));
    await tester.pumpAndSettle();

    expect(find.text('Detalle del partido'), findsOneWidget);

    expect(find.text('Posesión'), findsOneWidget);

    expect(find.byType(StatisticRow), findsWidgets);

    await tester.tap(find.text('Eventos'));
    await tester.pumpAndSettle();

    expect(find.text('Sustitución'), findsOneWidget);

    await tester.tap(find.text('Alineaciones'));
    await tester.pumpAndSettle();

    expect(find.byType(FootballPitch), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Finalizados'));
    await tester.pumpAndSettle();

    expect(find.byType(MatchCard), findsOneWidget);
    expect(find.text('Arsenal'), findsOneWidget);

    await tester.tap(find.text('Proximos'));
    await tester.pumpAndSettle();

    expect(find.byType(MatchCard), findsOneWidget);
    expect(find.text('Manchester United'), findsOneWidget);

    await tester.tap(find.text('Manchester United'));
    await tester.pumpAndSettle();

    expect(find.text('El partido aún no ha comenzado.'), findsOneWidget);

    expect(find.byType(StatisticRow), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Todos'));
    await tester.pumpAndSettle();

    expect(find.byType(MatchCard), findsNWidgets(3));

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsOneWidget);
  });
}
