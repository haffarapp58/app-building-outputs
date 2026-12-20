import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _toggle(Habit habit) {
    HapticFeedback.selectionClick();
    store.toggle(habit);
  }

  void _remove(BuildContext context, Habit habit) {
    final int index = store.removeHabit(habit);
    if (index < 0) {
      return;
    }
    HapticFeedback.mediumImpact();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(habit, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = store.habits;
        final int done = store.doneToday;

        return CustomScrollView(
          primary: false,
          key: const PageStorageKey<String>('habits'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    habits.isEmpty
                        ? 'Your routines will appear here.'
                        : '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'}, $done done today. Tap a card to check it off.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (habits.isEmpty)
                    EmptyState(
                      emoji: '📋',
                      title: 'No habits yet',
                      message:
                          'Add your first routine and it will join your daily checklist right away.',
                      actionLabel: 'Add habit',
                      onAction: () => showAddHabitSheet(context, store),
                    )
                  else ...<Widget>[
                    for (final Habit habit in habits) ...<Widget>[
                      HabitTile(
                        habit: habit,
                        date: store.today,
                        onToggle: () => _toggle(habit),
                        onDelete: () => _remove(context, habit),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showAddHabitSheet(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add habit'),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}
