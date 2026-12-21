import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_tracker.dart';
import 'habits_page.dart';
import 'progress_page.dart';
import 'today_page.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key, required this.tracker});

  final HabitTracker tracker;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  void _openDay(int day) {
    widget.tracker.selectDay(day);
    setState(() {
      _index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          TodayPage(tracker: widget.tracker),
          HabitsPage(tracker: widget.tracker),
          ProgressPage(tracker: widget.tracker, onOpenDay: _openDay),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int index) {
          HapticFeedback.selectionClick();
          setState(() {
            _index = index;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline_rounded),
            selectedIcon: Icon(Icons.check_circle_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt_rounded),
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
