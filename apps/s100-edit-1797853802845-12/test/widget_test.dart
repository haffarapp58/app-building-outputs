import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_12/main.dart';

void main() {
  testWidgets('shows the daily checklist and bottom navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress12App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Take five slow breaths'), findsOneWidget);
  });
}
