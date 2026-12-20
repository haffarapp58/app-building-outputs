import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_9_1/main.dart';

void main() {
  testWidgets('shows the daily checklist on launch', (WidgetTester tester) async {
    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();

    expect(find.text('Load 9-1'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
