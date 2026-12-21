import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit_scope.dart';
import 'models.dart';
import 'screens/habits_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/today_screen.dart';
import 'widgets/habit_editor_sheet.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _select(int index) {
    if (index == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  void _openAddHabit() {
    showHabitEditor(context);
  }

  void _openEditHabit(Habit habit) {
    showHabitEditor(context, habit: habit);
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final List<_PrimaryAction> actions = <_PrimaryAction>[
      _PrimaryAction(
        label: 'Add a habit',
        icon: Icons.add_rounded,
        onPressed: _openAddHabit,
      ),
      _PrimaryAction(
        label: 'New habit',
        icon: Icons.add_rounded,
        onPressed: _openAddHabit,
      ),
      _PrimaryAction(
        label: "Open today's checklist",
        icon: Icons.checklist_rounded,
        onPressed: () => _select(0),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          TodayScreen(onAddHabit: _openAddHabit),
          HabitsScreen(
            onAddHabit: _openAddHabit,
            onEditHabit: _openEditHabit,
          ),
          InsightsScreen(onAddHabit: _openAddHabit),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (store.hasHabits) _PrimaryActionBar(action: actions[_index]),
          NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.fact_check_outlined),
                selectedIcon: Icon(Icons.fact_check_rounded),
                label: 'Habits',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Insights',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrimaryAction {
  const _PrimaryAction({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
}

class _PrimaryActionBar extends StatelessWidget {
  const _PrimaryActionBar({required this.action});

  final _PrimaryAction action;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const ValueKey<String>('primary-action'),
            onPressed: action.onPressed,
            icon: Icon(action.icon),
            label: Text(action.label, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
