import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_167/main.dart';

void main() {
  testWidgets('habit tracker renders its daily checklist', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
