import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_0_1/main.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Mark all done'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 4'), findsWidgets);
    expect(find.text('Done today'), findsOneWidget);
  });
}
