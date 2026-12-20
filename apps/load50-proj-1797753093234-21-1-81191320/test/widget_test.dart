import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_21_1/app.dart';
import 'package:load_21_1/state/habit_tracker.dart';
import 'package:load_21_1/widgets/habit_checklist_tile.dart';

void main() {
  testWidgets('opens on Today with the daily checklist', (tester) async {
    final tracker = HabitTracker(
      clock: () => DateTime(2026, 12, 20, 9, 30),
    );
    addTearDown(tracker.dispose);

    await tester.pumpWidget(LoadApp(tracker: tracker));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(HabitChecklistTile), findsWidgets);
    expect(find.text('Halfway there'), findsOneWidget);
  });
}
