import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_18/app.dart';

void main() {
  testWidgets('shows the daily checklist and toggles a habit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress18App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Done today'), findsOneWidget);
  });
}
