import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_39_1/app.dart';
import 'package:load_39_1/screens/habits_screen.dart';
import 'package:load_39_1/state/habit_store.dart';
import 'package:load_39_1/widgets/habit_editor_sheet.dart';

void main() {
  DateTime fixedNow() => DateTime(2026, 12, 16, 9, 30);

  HabitStore buildStore() => HabitStore(now: fixedNow);

  void usePhoneSurface(WidgetTester tester, {double height = 1400}) {
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = Size(390 * 3, height * 3);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpApp(WidgetTester tester, HabitStore store) async {
    await tester.pumpWidget(LoadApp(store: store));
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder inSheet(Finder matching) {
    return find.descendant(of: find.byType(HabitEditorSheet), matching: matching);
  }

  testWidgets('smoke test: Today shows the daily checklist', (WidgetTester tester) async {
    usePhoneSurface(tester);
    final HabitStore store = buildStore();
    await pumpApp(tester, store);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Ready when you are'), findsOneWidget);
    expect(find.text('0 of 5 done'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('Morning walk'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add habit'), findsOneWidget);
  });

  testWidgets('checking off every habit celebrates a finished day', (WidgetTester tester) async {
    usePhoneSurface(tester);
    final HabitStore store = buildStore();
    await pumpApp(tester, store);

    for (final String name in <String>[
      'Drink water',
      'Read 10 pages',
      'Morning walk',
      'Meditate',
      'Lights out by 11',
    ]) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }

    expect(store.doneCount(store.today), 5);
    expect(find.text('All done for today'), findsOneWidget);
    expect(find.text('5 of 5 done'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();
    expect(store.doneCount(store.today), 4);
    expect(find.text('Almost there'), findsOneWidget);
  });

  testWidgets('a new habit can be added from the editor sheet', (WidgetTester tester) async {
    usePhoneSurface(tester);
    final HabitStore store = buildStore();
    await pumpApp(tester, store);

    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();
    expect(find.byType(HabitEditorSheet), findsOneWidget);
    expect(find.text('New habit'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Stretch for five minutes');
    await tester.tap(inSheet(find.widgetWithText(FilledButton, 'Add habit')));
    await tester.pumpAndSettle();

    expect(find.byType(HabitEditorSheet), findsNothing);
    expect(store.habits.length, 6);
    expect(find.text('Stretch for five minutes'), findsOneWidget);
    expect(find.text('Stretch for five minutes added to your checklist.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('the editor validates the name and a habit can be deleted and restored', (WidgetTester tester) async {
    usePhoneSurface(tester);
    final HabitStore store = buildStore();
    await pumpApp(tester, store);

    await openTab(tester, 'Habits');
    expect(find.byType(HabitsScreen), findsOneWidget);
    expect(find.text('Meditate'), findsOneWidget);

    await tester.tap(find.text('Meditate'));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(inSheet(find.widgetWithText(FilledButton, 'Save changes')));
    await tester.pumpAndSettle();
    expect(find.text('Give this habit a short name.'), findsOneWidget);
    expect(find.byType(HabitEditorSheet), findsOneWidget);

    await tester.tap(inSheet(find.text('Delete habit')));
    await tester.pumpAndSettle();
    expect(find.byType(HabitEditorSheet), findsNothing);
    expect(store.habits.length, 4);
    expect(find.text('Meditate deleted.'), findsOneWidget);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
    await tester.pumpAndSettle();
    expect(store.habits.length, 5);
    expect(find.text('Meditate'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('empty states offer one clear action on every tab', (WidgetTester tester) async {
    usePhoneSurface(tester);
    final HabitStore store = buildStore();
    for (final habit in store.habits.toList()) {
      store.removeHabit(habit.id);
    }
    await pumpApp(tester, store);

    expect(find.text('Start with one small habit'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add your first habit'), findsOneWidget);

    await openTab(tester, 'Habits');
    expect(find.text('No habits yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Create a habit'), findsOneWidget);

    await openTab(tester, 'Progress');
    expect(find.text('Nothing to measure yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add a habit'), findsOneWidget);
  });

  testWidgets('all tabs and the editor hold up at 135% text scale on a small phone', (WidgetTester tester) async {
    usePhoneSurface(tester, height: 740);
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final HabitStore store = buildStore();
    await pumpApp(tester, store);

    expect(find.text('Daily checklist'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Add habit'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Add habit'), findsOneWidget);

    await openTab(tester, 'Habits');
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'New habit'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'New habit'), findsOneWidget);

    await openTab(tester, 'Progress');
    await tester.scrollUntilVisible(
      find.text('Load 39-1 · Small steps, every day'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Load 39-1 · Small steps, every day'), findsOneWidget);

    await openTab(tester, 'Today');
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();
    expect(find.byType(HabitEditorSheet), findsOneWidget);

    await tester.scrollUntilVisible(
      inSheet(find.text('Cancel')),
      200,
      scrollable: inSheet(find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.text('Cancel')));
    await tester.pumpAndSettle();
    expect(find.byType(HabitEditorSheet), findsNothing);
  });
}
