import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_86/main.dart';

void main() {
  testWidgets('shows the daily checklist on Today', (WidgetTester tester) async {
    await tester.pumpWidget(const Stress86App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
  });
}
