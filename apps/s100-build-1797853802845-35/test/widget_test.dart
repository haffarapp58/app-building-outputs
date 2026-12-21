import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_35/app.dart';
import 'package:stress_35/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and updates progress when a habit is checked', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = HabitStore(today: DateTime(2026, 12, 21));
    await tester.pumpWidget(Stress35App(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Stress 35'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('2 of 4 done'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('habit-tile-habit-0')));
    await tester.pumpAndSettle();

    expect(store.completedToday, 1);
    expect(find.text('1 of 4 done'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Insights'),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 2);
    expect(find.text('35-day rhythm'), findsOneWidget);
  });
}
