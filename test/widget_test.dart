import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fanaticos360/main.dart';

void main() {
  testWidgets('Home displays football competitions and navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: Fanaticos360App()));

    await tester.pumpAndSettle();

    expect(find.text('Competiciones'), findsOneWidget);
    expect(find.text('1.000.000'), findsOneWidget);
    expect(find.text('Premier League'), findsOneWidget);

    await tester.tap(find.text('Premier League'));
    await tester.pumpAndSettle();

    expect(find.text('Listado de partidos próximamente'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Competiciones'), findsOneWidget);
  });
}
