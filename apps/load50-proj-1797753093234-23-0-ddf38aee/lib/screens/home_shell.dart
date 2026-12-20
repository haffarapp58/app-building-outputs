import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/loading_scaffold.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final HabitStore _store;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _store = HabitStore();
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _openAddHabit() {
    showAddHabitSheet(context, _store);
  }

  void _goToHabits() {
    if (_index != 1) {
      setState(() => _index = 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (BuildContext context, Widget? child) {
        if (_store.isLoading) {
          return const LoadingScaffold();
        }
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: <Widget>[
              TodayScreen(store: _store, onAddHabit: _openAddHabit),
              HabitsScreen(store: _store, onAddHabit: _openAddHabit),
              ProgressScreen(
                store: _store,
                onAddHabit: _openAddHabit,
                onReviewHabits: _goToHabits,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (int value) {
              HapticFeedback.selectionClick();
              setState(() => _index = value);
            },
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.check_circle_outline_rounded),
                selectedIcon: Icon(Icons.check_circle_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.playlist_add_check_rounded),
                selectedIcon: Icon(Icons.playlist_add_check_circle_rounded),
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
      },
    );
  }
}
