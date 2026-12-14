import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_192/main.dart';

void main() {
  testWidgets('renders the daily checklist with habits', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily Checklist'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('Drink water'), findsOneWidget);
  });

  testWidgets('checking a habit updates the progress label', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Meditate'), findsOneWidget);
    await tester.tap(find.text('Meditate'));
    await tester.pumpAndSettle();

    expect(find.text('5 of 5 habits done today'), findsOneWidget);
  });
}
