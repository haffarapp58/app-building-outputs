import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_7/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byIcon(Icons.checklist_rounded), findsWidgets);
  });
}
