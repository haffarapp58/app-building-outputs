import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_14_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily progress'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('1 of 4'), findsOneWidget);

    await tester.tap(find.text('Drink water').first);
    await tester.pumpAndSettle();

    expect(find.text('2 of 4'), findsOneWidget);
    expect(find.textContaining('Load 14-0'), findsWidgets);
  });
}
