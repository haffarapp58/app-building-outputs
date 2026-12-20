import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          TodayScreen(store: widget.store),
          HabitsScreen(store: widget.store),
          ProgressScreen(store: widget.store),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          if (index == _index) {
            return;
          }
          HapticFeedback.selectionClick();
          setState(() => _index = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.check_circle_outline),
            selectedIcon:
                Icon(Icons.check_circle, color: scheme.onSecondaryContainer),
            label: 'Today',
            tooltip: 'Daily checklist',
          ),
          NavigationDestination(
            icon: const Icon(Icons.playlist_add_check_outlined),
            selectedIcon: Icon(
              Icons.playlist_add_check,
              color: scheme.onSecondaryContainer,
            ),
            label: 'Habits',
            tooltip: 'Manage habits',
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon:
                Icon(Icons.insights, color: scheme.onSecondaryContainer),
            label: 'Progress',
            tooltip: 'Weekly progress',
          ),
        ],
      ),
    );
  }
}
