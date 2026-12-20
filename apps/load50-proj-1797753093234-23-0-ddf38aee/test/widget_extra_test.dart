import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_23_0/app.dart';

void main() {
  testWidgets('navigation and sheet at 135 percent on a very small screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(960, 1704);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const HabitApp());
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byTooltip('Previous day'));
    await tester.pumpAndSettle();
    expect(find.text('Checklist'), findsWidgets);
    await tester.tap(find.widgetWithText(TextButton, 'Today'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Daily checklist'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Daily checklist'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('4 active habits'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    final Finder newHabit = find.text('New habit');
    await tester.scrollUntilVisible(
      newHabit,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(newHabit);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Stretch');
    await tester.pumpAndSettle();
    final Finder addButton = find.widgetWithText(FilledButton, 'Add habit');
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.text('Stretch'), findsWidgets);
  });
}
