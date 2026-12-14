import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_017/main.dart';

void main() {
  testWidgets('renders the habit tracker with its core widgets', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
  });
}
