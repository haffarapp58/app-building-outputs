import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_46_1/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigates between sections', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily check-in'), findsOneWidget);
    expect(find.text('Morning walk'), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('This week'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Haptic feedback'), findsOneWidget);
  });
}
