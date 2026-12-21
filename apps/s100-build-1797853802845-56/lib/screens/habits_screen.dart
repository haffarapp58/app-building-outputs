import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;

        if (habits.isEmpty) {
          return EmptyState(
            icon: Icons.format_list_bulleted,
            title: 'No habits yet',
            message:
                'Habits you add will show up here so you can rename or remove them.',
            actionLabel: 'Add habit',
            onAction: () => showHabitEditor(context, store),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            Text(
              'Your daily checklist',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Keep the list short and kind to yourself.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ...habits.map((Habit habit) {
              final rate = habit.completionRate(store.elapsedWeekDays);
              final percent = (rate * 100).round();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  margin: EdgeInsets.zero,
                  elevation: 0,
                  color: scheme.surfaceContainerHigh,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                    leading: CircleAvatar(
                      radius: 22,
                      backgroundColor: scheme.surfaceContainerHighest,
                      child: Text(
                        habit.emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                    title: Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '$percent% this week',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      tooltip: 'Habit options',
                      onSelected: (String value) {
                        if (value == 'edit') {
                          showHabitEditor(context, store, habit: habit);
                        } else if (value == 'delete') {
                          _confirmDelete(context, habit);
                        }
                      },
                      itemBuilder: (BuildContext context) {
                        return const <PopupMenuEntry<String>>[
                          PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: <Widget>[
                                Icon(Icons.edit_outlined),
                                SizedBox(width: 12),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: <Widget>[
                                Icon(Icons.delete_outline),
                                SizedBox(width: 12),
                                Text('Delete'),
                              ],
                            ),
                          ),
                        ];
                      },
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => showHabitEditor(context, store),
              icon: const Icon(Icons.add),
              label: const Text('New habit'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.deleteHabit(habit);
    }
  }
}
