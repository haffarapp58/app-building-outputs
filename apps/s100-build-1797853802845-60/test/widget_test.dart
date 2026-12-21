import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_60/app.dart';
import 'package:stress_60/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = HabitStore(clock: () => DateTime(2026, 12, 21, 9));
    await tester.pumpWidget(Stress60App(store: store));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Take a slow breath'), findsOneWidget);
    expect(find.text('0/5'), findsOneWidget);

    await tester.tap(find.text('Take a slow breath'));
    await tester.pumpAndSettle();

    expect(find.text('1/5'), findsOneWidget);
    expect(find.text('Done today · 1-day streak'), findsOneWidget);
    expect(store.completedCountOn(DateTime(2026, 12, 21)), 1);
  });
}
