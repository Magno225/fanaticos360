import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fanaticos360/main.dart';
import 'package:fanaticos360/features/football/presentation/widgets/match_card.dart';

void main() {
  testWidgets('Football matches and filters work', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: Fanaticos360App()));

    await tester.pumpAndSettle();

    expect(find.text('Competiciones'), findsOneWidget);
    expect(find.text('1.000.000'), findsOneWidget);

    await tester.tap(find.text('Premier League'));
    await tester.pumpAndSettle();

    expect(find.byType(MatchCard), findsNWidgets(3));

    await tester.tap(find.text('En directo'));
    await tester.pumpAndSettle();

    expect(find.byType(MatchCard), findsOneWidget);
    expect(find.text('Liverpool'), findsOneWidget);

    await tester.tap(find.text('Finalizados'));
    await tester.pumpAndSettle();

    expect(find.byType(MatchCard), findsOneWidget);
    expect(find.text('Arsenal'), findsOneWidget);

    await tester.tap(find.text('Proximos'));
    await tester.pumpAndSettle();

    expect(find.byType(MatchCard), findsOneWidget);
    expect(find.text('Manchester United'), findsOneWidget);

    await tester.tap(find.text('Todos'));
    await tester.pumpAndSettle();

    expect(find.byType(MatchCard), findsNWidgets(3));

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Competiciones'), findsOneWidget);
  });
}
