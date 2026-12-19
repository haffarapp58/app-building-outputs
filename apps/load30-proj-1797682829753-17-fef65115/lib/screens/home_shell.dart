import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _selectTab(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  Future<void> _openEditor({Habit? habit}) async {
    final store = HabitScope.read(context);
    HapticFeedback.selectionClick();
    final draft = await showHabitEditorSheet(context, habit: habit);
    if (draft == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (habit == null) {
      final created = store.addHabit(draft);
      final when = created.isScheduledOn(store.today)
          ? 'It is on today\'s checklist.'
          : 'It will appear on its scheduled days.';
      messenger.showSnackBar(
        SnackBar(content: Text('${created.name} added. $when')),
      );
    } else {
      store.updateHabit(
        habit.copyWith(
          name: draft.name,
          emoji: draft.emoji,
          dayPart: draft.dayPart,
          repeatRule: draft.repeatRule,
          customWeekdays: draft.customWeekdays,
        ),
      );
      messenger.showSnackBar(
        SnackBar(content: Text('${draft.name} updated.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final today = store.today;
    final showFab = switch (_index) {
      0 => store.habitsForDay(today).isNotEmpty,
      1 => store.allHabits.isNotEmpty,
      _ => false,
    };

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          TodayScreen(
            onOpenHabits: () => _selectTab(1),
            onCreateHabit: () => _openEditor(),
          ),
          HabitsScreen(
            onCreateHabit: () => _openEditor(),
            onEditHabit: (habit) => _openEditor(habit: habit),
          ),
          ProgressScreen(
            onCreateHabit: () => _openEditor(),
            onOpenHabits: () => _selectTab(1),
          ),
        ],
      ),
      floatingActionButton: showFab
          ? FloatingActionButton.extended(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New habit'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
