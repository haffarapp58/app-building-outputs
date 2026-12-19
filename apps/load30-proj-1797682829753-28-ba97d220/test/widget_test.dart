import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_28/main.dart';

void main() {
  testWidgets('habit checklist renders and toggles a habit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.text('Not done yet'), findsOneWidget);

    await tester.tap(find.text('Read 10 pages'));
    await tester.pumpAndSettle();

    expect(find.text('Done today'), findsNWidgets(3));
    expect(find.text('Not done yet'), findsNothing);
  });
}
