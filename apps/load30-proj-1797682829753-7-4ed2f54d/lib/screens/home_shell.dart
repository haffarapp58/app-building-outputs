import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'stats_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final HabitStore _store = HabitStore();
  int _index = 0;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _createHabit() async {
    final draft = await showHabitEditorSheet(context);
    if (draft == null || !mounted) return;
    _store.addHabit(
      name: draft.name,
      icon: draft.icon,
      color: draft.color,
    );
    HapticFeedback.mediumImpact();
    _showMessage('Habit added');
  }

  Future<void> _editHabit(Habit habit) async {
    final draft = await showHabitEditorSheet(context, habit: habit);
    if (draft == null || !mounted) return;
    _store.updateHabit(
      habit,
      name: draft.name,
      icon: draft.icon,
      color: draft.color,
    );
    _showMessage('Habit updated');
  }

  void _deleteHabit(Habit habit) {
    final index = _store.indexOf(habit);
    _store.removeHabit(habit);
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.restoreHabit(habit, index),
          ),
        ),
      );
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = DateTime.now();
    final titles = <String>['Today', 'Your habits', 'Progress'];
    final subtitles = <String>[
      longDate(today),
      'Keep the routine gentle',
      'Last 7 days',
    ];

    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(titles[_index]),
                const SizedBox(height: 2),
                Text(
                  subtitles[_index],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          body: SafeArea(
            top: false,
            child: IndexedStack(
              index: _index,
              children: [
                TodayScreen(store: _store, onAddHabit: _createHabit),
                HabitsScreen(
                  store: _store,
                  onAddHabit: _createHabit,
                  onEditHabit: _editHabit,
                  onDeleteHabit: _deleteHabit,
                ),
                StatsScreen(store: _store, onAddHabit: _createHabit),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (index) {
              HapticFeedback.selectionClick();
              setState(() => _index = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist_rounded),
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
      },
    );
  }
}
