import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import 'habits_screen.dart';
import 'insights_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final HabitStore _store = HabitStore.seeded();
  int _index = 0;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _addHabit() async {
    final draft = await showAddHabitSheet(context);
    if (draft == null) {
      return;
    }
    _store.addHabit(
      name: draft.name,
      emoji: draft.emoji,
      colorSeed: draft.colorIndex,
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${draft.name} added to your checklist.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          TodayScreen(store: _store, onAddHabit: _addHabit),
          HabitsScreen(store: _store, onAddHabit: _addHabit),
          InsightsScreen(store: _store, onAddHabit: _addHabit),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.rule_rounded),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_rounded),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}
