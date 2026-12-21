import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_76/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(const Stress76App());
    await tester.pump();

    expect(find.text('Stress 76'), findsWidgets);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
  });
}
