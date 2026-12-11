import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fanaticos360/main.dart';

void main() {
  testWidgets('Fanaticos 360 home screen loads', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: Fanaticos360App()));

    await tester.pumpAndSettle();

    expect(find.text('Tu mundo deportivo en un solo lugar'), findsOneWidget);
  });
}
