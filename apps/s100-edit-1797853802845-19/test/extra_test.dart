import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_19/main.dart';

void main() {
  testWidgets('core flows', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const Stress19App());
    await tester.pumpAndSettle();
    expect(find.text('Daily checklist'), findsOneWidget);

    await tester.tap(find.text('Morning stretch'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4 checked in'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);
    expect(find.text('Habit consistency'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('Your habits'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Add a habit'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Practice piano');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();
    expect(find.text('Practice piano'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Remove Practice piano'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove Practice piano'));
    await tester.pumpAndSettle();
    expect(find.text('Remove Practice piano?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Practice piano'), findsNothing);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Daily checklist'), findsOneWidget);
  });
}
