import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitAction { edit, remove }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  Future<void> _editHabit(BuildContext context, Habit habit) async {
    final HabitDraft? draft = await showHabitEditor(context, initial: habit);
    if (draft == null) {
      return;
    }
    store.updateHabit(habit.id, name: draft.name, emoji: draft.emoji);
    HapticFeedback.mediumImpact();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${draft.name} updated')),
      );
  }

  void _removeHabit(BuildContext context, Habit habit) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Habit? removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removed.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              HapticFeedback.selectionClick();
              store.restoreHabit(removed);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;
        final DateTime today = store.today;

        if (habits.isEmpty) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: <Widget>[
              EmptyState(
                emoji: '🧺',
                title: 'No habits yet',
                message:
                    'Add the routines you want to keep. You can edit or remove them at any time.',
                actionLabel: 'Add a habit',
                onAction: onAddHabit,
              ),
            ],
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            Text(
              'Shape the list to fit your day. Each card shows the last seven days.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            for (final Habit habit in habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HabitDetailCard(
                  habit: habit,
                  today: today,
                  onEdit: () => _editHabit(context, habit),
                  onRemove: () => _removeHabit(context, habit),
                ),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAddHabit,
                icon: const Icon(Icons.add),
                label: const Text('Add habit'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HabitDetailCard extends StatelessWidget {
  const _HabitDetailCard({
    required this.habit,
    required this.today,
    required this.onEdit,
    required this.onRemove,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = habit.currentStreak(today);
    final int total = habit.totalCompletions;
    final List<DateTime> days = List<DateTime>.generate(
      7,
      (int index) => today.subtract(Duration(days: 6 - index)),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${pluralize(streak, 'day')} streak  •  ${pluralize(total, 'check-in')}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<_HabitAction>(
                tooltip: 'Habit options',
                icon: const Icon(Icons.more_vert),
                onSelected: (_HabitAction action) {
                  switch (action) {
                    case _HabitAction.edit:
                      onEdit();
                    case _HabitAction.remove:
                      onRemove();
                  }
                },
                itemBuilder: (BuildContext context) =>
                    <PopupMenuEntry<_HabitAction>>[
                  const PopupMenuItem<_HabitAction>(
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
                    value: _HabitAction.remove,
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.delete_outline, color: scheme.error),
                        const SizedBox(width: 12),
                        Text('Remove', style: TextStyle(color: scheme.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: <Widget>[
                for (final DateTime day in days)
                  Expanded(
                    child: _DayDot(
                      day: day,
                      today: today,
                      completed: habit.isCompletedOn(day),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.day,
    required this.today,
    required this.completed,
  });

  final DateTime day;
  final DateTime today;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppColors appColors = context.appColors;
    final bool isToday = isSameDay(day, today);

    return Semantics(
      label:
          '${longDateLabel(day)}: ${completed ? 'done' : 'not done'}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              shortWeekdayLabel(day),
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: completed
                  ? appColors.success
                  : scheme.surfaceContainerHighest,
              border: Border.all(
                color: completed
                    ? appColors.success
                    : isToday
                        ? scheme.primary
                        : scheme.outlineVariant,
                width: isToday && !completed ? 2 : 1,
              ),
            ),
            child: completed
                ? Icon(Icons.check, size: 16, color: appColors.onSuccess)
                : null,
          ),
        ],
      ),
    );
  }
}
