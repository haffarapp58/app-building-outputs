import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_45/app.dart';

void main() {
  testWidgets('shows the daily checklist shell', (WidgetTester tester) async {
    await tester.pumpWidget(const Stress45App());
    await tester.pumpAndSettle();

    expect(find.text('Stress 45'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
  });
}
