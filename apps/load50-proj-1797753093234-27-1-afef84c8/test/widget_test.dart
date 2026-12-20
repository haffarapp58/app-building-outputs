import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_27_1/app.dart';

void main() {
  testWidgets('shows the daily checklist and section navigation',
      (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
