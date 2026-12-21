import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.store.refresh();
    }
  }

  void _selectTab(int index) {
    if (index == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  Future<void> _openAddHabit() async {
    final draft = await showModalBottomSheet<HabitDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const AddHabitSheet(),
    );
    if (draft == null || !mounted) {
      return;
    }

    widget.store.addHabit(
      name: draft.name,
      icon: draft.icon,
      colorValue: draft.colorValue,
    );
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text('${draft.name} added to your day')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: <Widget>[
              TodayScreen(
                key: const PageStorageKey<String>('today'),
                store: widget.store,
                onAddHabit: _openAddHabit,
                onOpenProgress: () => _selectTab(1),
              ),
              ProgressScreen(
                key: const PageStorageKey<String>('progress'),
                store: widget.store,
                onAddHabit: _openAddHabit,
                onOpenToday: () => _selectTab(0),
              ),
              HabitsScreen(
                key: const PageStorageKey<String>('habits'),
                store: widget.store,
                onAddHabit: _openAddHabit,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _selectTab,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.checklist_rounded),
                selectedIcon: Icon(Icons.fact_check_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_rounded),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Progress',
              ),
              NavigationDestination(
                icon: Icon(Icons.tune_rounded),
                selectedIcon: Icon(Icons.tune_rounded),
                label: 'Habits',
              ),
            ],
          ),
        );
      },
    );
  }
}
