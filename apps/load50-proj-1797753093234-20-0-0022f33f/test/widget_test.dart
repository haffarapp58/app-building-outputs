import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_20_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and primary navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const Load20App());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning stretch'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
