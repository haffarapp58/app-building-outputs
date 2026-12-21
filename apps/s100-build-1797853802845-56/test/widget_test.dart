import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_56/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (WidgetTester tester) async {
    await tester.pumpWidget(const Stress56App());
    await tester.pumpAndSettle();

    expect(find.text("Today's habits"), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
