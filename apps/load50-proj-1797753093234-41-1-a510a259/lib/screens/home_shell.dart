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
  static const List<String> _titles = ['Today', 'Habits', 'Progress'];

  late final HabitStore _store;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _store = HabitStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openEditor([Habit? habit]) async {
    final editing = habit != null;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      builder: (sheetContext) {
        return HabitEditorSheet(
          habit: habit,
          onSubmit: (name, icon, color) {
            if (habit == null) {
              _store.addHabit(name: name, icon: icon, color: color);
            } else {
              _store.updateHabit(
                habit: habit,
                name: name,
                icon: icon,
                color: color,
              );
            }
          },
        );
      },
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              editing ? 'Habit updated.' : 'Habit added to your day.',
            ),
          ),
        );
    }
  }

  Future<void> _deleteHabit(Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'This removes the habit and its check-ins from this session. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      _store.deleteHabit(habit);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Habit deleted.')));
    }
  }

  void _selectTab(int value) {
    if (value == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                _titles[_index],
                key: ValueKey<String>(_titles[_index]),
              ),
            ),
          ),
          body: IndexedStack(
            index: _index,
            children: [
              TodayScreen(store: _store, onAddHabit: () => _openEditor()),
              HabitsScreen(
                store: _store,
                onAddHabit: () => _openEditor(),
                onEditHabit: (habit) => _openEditor(habit),
                onDeleteHabit: (habit) => _deleteHabit(habit),
              ),
              ProgressScreen(
                store: _store,
                onAddHabit: () => _openEditor(),
                onReviewHabits: () => _selectTab(1),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.check_circle_outline_rounded),
                selectedIcon: Icon(Icons.check_circle_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.format_list_bulleted_rounded),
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
