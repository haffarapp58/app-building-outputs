import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  Future<void> _deleteHabit(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'This removes the habit and all of its check-in history.',
          ),
          actions: <Widget>[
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

    if (confirmed != true || !context.mounted) {
      return;
    }
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    store.deleteHabit(habit);
    HapticFeedback.mediumImpact();
    messenger.showSnackBar(const SnackBar(content: Text('Habit deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitStore store = HabitScope.of(context);

    return SafeArea(
      top: false,
      child: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                Text(
                  store.isEmpty
                      ? 'Build a checklist that fits your day.'
                      : 'Your habits, one small action at a time.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (store.isEmpty)
                  EmptyState(
                    icon: Icons.category_rounded,
                    title: 'Your habit list is empty',
                    message:
                        'Create a habit, choose an icon and start checking it off each day.',
                    actionLabel: 'New habit',
                    onAction: () => showHabitSheet(context),
                  )
                else
                  ...store.habits.map((Habit habit) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitCard(
                        habit: habit,
                        onTap: () => showHabitSheet(context, habit: habit),
                        onAction: (_HabitAction action) {
                          if (action == _HabitAction.edit) {
                            showHabitSheet(context, habit: habit);
                          } else {
                            _deleteHabit(context, store, habit);
                          }
                        },
                      ),
                    );
                  }),
              ],
            ),
          ),
          if (!store.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => showHabitSheet(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New habit'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.onTap,
    required this.onAction,
  });

  final Habit habit;
  final VoidCallback onTap;
  final ValueChanged<_HabitAction> onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitStore store = HabitScope.of(context);
    final int streak = store.streakFor(habit);
    final int checkins = habit.completedDays.length;
    final int week = store.completionsInLastDays(habit, 7);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: habit.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$checkins check-ins · $week of 7 days',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (streak > 0) ...<Widget>[
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 15,
                            color: scheme.tertiary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streak == 1
                                  ? '1 day streak'
                                  : '$streak day streak',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.tertiary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<_HabitAction>(
                tooltip: 'Habit options',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: onAction,
                itemBuilder: (BuildContext context) {
                  return const <PopupMenuEntry<_HabitAction>>[
                    PopupMenuItem<_HabitAction>(
                      value: _HabitAction.edit,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 12),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem<_HabitAction>(
                      value: _HabitAction.delete,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline_rounded),
                          SizedBox(width: 12),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
