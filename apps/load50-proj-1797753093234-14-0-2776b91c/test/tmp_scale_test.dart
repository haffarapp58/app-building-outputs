import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_14_0/main.dart';
import 'package:load_14_0/screens/habits_screen.dart';

void main() {
  testWidgets('small phone, 135% text, dark mode, all tabs and add sheet', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Habits').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final habitsAdd = find.descendant(
      of: find.byType(HabitsScreen),
      matching: find.widgetWithText(FilledButton, 'Add habit'),
    );
    await tester.scrollUntilVisible(habitsAdd, 200,
        scrollable: find.descendant(
            of: find.byType(HabitsScreen), matching: find.byType(Scrollable)));
    await tester.pumpAndSettle();
    await tester.tap(habitsAdd);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField), 'Stretch for five minutes');
    await tester.pump();
    final sheetAdd = find.widgetWithText(FilledButton, 'Add habit').last;
    await tester.ensureVisible(sheetAdd);
    await tester.pumpAndSettle();
    await tester.tap(sheetAdd);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Stretch for five minutes'), findsWidgets);

    await tester.tap(find.text('Progress').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Today').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
