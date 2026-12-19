import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_16/main.dart';

void main() {
  testWidgets('shows the daily checklist and bottom navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily progress'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
