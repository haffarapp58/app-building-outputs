import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_badge.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/week_dots.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) => _HabitsView(tracker: tracker),
    );
  }
}

class _HabitsView extends StatelessWidget {
  const _HabitsView({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = tracker.habits;
    final dates = tracker.lastSevenDates;

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(
              habits.isEmpty
                  ? [
                      const SizedBox(height: 16),
                      EmptyState(
                        icon: Icons.track_changes_rounded,
                        title: 'No habits yet',
                        message: 'Add a small routine you want to repeat every '
                            'day. You can check it off on the Today tab.',
                        action: FilledButton.icon(
                          onPressed: () => showHabitFormSheet(context, tracker),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Create a habit'),
                        ),
                      ),
                    ]
                  : [
                      _RoutinesSummary(count: habits.length),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => showHabitFormSheet(context, tracker),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New habit'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('Your routines', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text(
                        'A week of check-ins at a glance.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final habit in habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _HabitManageCard(
                            habit: habit,
                            streak: tracker.currentStreak(habit),
                            dates: dates,
                            completed: [
                              for (final date in dates)
                                habit.isCompletedOn(
                                  HabitTracker.dateKey(date),
                                ),
                            ],
                            onEdit: () => showHabitFormSheet(
                              context,
                              tracker,
                              habit: habit,
                            ),
                            onDelete: () =>
                                _confirmDelete(context, tracker, habit),
                          ),
                        ),
                    ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RoutinesSummary extends StatelessWidget {
  const _RoutinesSummary({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.track_changes_rounded,
              size: 28,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count == 1 ? '1 daily habit' : '$count daily habits',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tap a routine to edit it, or check in on the Today tab.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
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

enum _HabitAction { edit, delete }

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.streak,
    required this.dates,
    required this.completed,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final List<DateTime> dates;
  final List<bool> completed;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final doneCount = completed.where((done) => done).length;
    final streakLabel = streak == 0
        ? 'No active streak'
        : streak == 1
            ? '1 day in a row'
            : '$streak days in a row';

    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  HabitBadge(icon: habit.icon, tone: habit.tone, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              streak > 0
                                  ? Icons.local_fire_department_rounded
                                  : Icons.local_fire_department_outlined,
                              size: 16,
                              color: streak > 0
                                  ? AppColors.streak(brightness)
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                streakLabel,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<_HabitAction>(
                    tooltip: 'Options for ${habit.name}',
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.more_horiz_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                    position: PopupMenuPosition.under,
                    onSelected: (action) {
                      switch (action) {
                        case _HabitAction.edit:
                          onEdit();
                        case _HabitAction.delete:
                          onDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem<_HabitAction>(
                        value: _HabitAction.edit,
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Edit',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem<_HabitAction>(
                        value: _HabitAction.delete,
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: scheme.error,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Delete',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: WeekDots(dates: dates, completed: completed),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$doneCount/7',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  HabitTracker tracker,
  Habit habit,
) async {
  final scheme = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
        title: Text('Delete ${habit.name}?'),
        content: const Text(
          'This removes the habit and its check-off history from this session.',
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

  if (confirmed != true || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final removed = tracker.removeHabit(habit.id);
  if (removed == null) return;
  HapticFeedback.mediumImpact();
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text('${removed.habit.name} deleted'),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          tracker.restoreHabit(removed.habit, removed.index);
          HapticFeedback.selectionClick();
        },
      ),
    ),
  );
}
