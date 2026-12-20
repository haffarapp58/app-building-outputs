import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onEditHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('Delete this habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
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
    if (confirmed != true) return;
    store.deleteHabit(habit);
    HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${habit.name} deleted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        if (store.isLoading) {
          return const LoadingSkeleton(title: 'Habits');
        }
        if (store.error != null) {
          return MessagePage(
            title: 'Habits',
            child: ErrorState(
              message: store.error!,
              onRetry: store.retryHydration,
            ),
          );
        }

        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;

        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Habits'),
              actions: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    tooltip: 'Add habit',
                    onPressed: onAddHabit,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  Text(
                    'Small daily actions, one clear list. Tap a habit to edit it.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.loop_rounded,
                      title: 'No habits yet',
                      message:
                          'Create a daily habit and it will appear on your checklist every morning.',
                      actionLabel: 'Create a habit',
                      onAction: onAddHabit,
                    )
                  else ...<Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _MetricTile(
                            icon: Icons.loop_rounded,
                            value: '${habits.length}',
                            label: 'daily habits',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetricTile(
                            icon: Icons.local_fire_department_rounded,
                            value: '${store.bestStreak} days',
                            label: 'best streak',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const SectionHeader(title: 'Your routines'),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits) ...<Widget>[
                      _HabitCard(
                        habit: habit,
                        store: store,
                        onEdit: () => onEditHabit(habit),
                        onDelete: () => _confirmDelete(context, habit),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a habit'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    value,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.store,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final HabitStore store;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = store.streakFor(habit);
    final int weekly = store.weeklyCountFor(habit);
    final String subtitle = streak > 0
        ? 'Daily · $streak day streak'
        : 'Daily · $weekly check-ins this week';

    return Card(
      color: scheme.surfaceContainerLow,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  HabitIconBadge(icon: habit.icon, color: habit.color),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(habit.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<_HabitAction>(
                    tooltip: 'Habit options',
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (_HabitAction action) {
                      if (action == _HabitAction.edit) {
                        onEdit();
                      } else {
                        onDelete();
                      }
                    },
                    itemBuilder: (BuildContext context) {
                      return <PopupMenuEntry<_HabitAction>>[
                        const PopupMenuItem<_HabitAction>(
                          value: _HabitAction.edit,
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.edit_outlined),
                              SizedBox(width: 12),
                              Text('Edit habit'),
                            ],
                          ),
                        ),
                        PopupMenuItem<_HabitAction>(
                          value: _HabitAction.delete,
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.delete_outline_rounded, color: scheme.error),
                              const SizedBox(width: 12),
                              Text(
                                'Delete habit',
                                style: TextStyle(color: scheme.error),
                              ),
                            ],
                          ),
                        ),
                      ];
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: _WeekDots(habit: habit, today: store.today),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$weekly of 7 days',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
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

enum _HabitAction { edit, delete }

class _WeekDots extends StatelessWidget {
  const _WeekDots({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color accent = habitAccent(context, habit.color);
    final Color checkColor =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
            ? Colors.white
            : Colors.black;

    return Semantics(
      label: 'Last 7 days of ${habit.name}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var index = 0; index < 7; index += 1) ...<Widget>[
            Builder(
              builder: (BuildContext context) {
                final DateTime day = shiftDays(today, index - 6);
                final bool complete = habit.isCompletedOn(day);
                final bool isToday = index == 6;
                return Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: complete
                        ? accent
                        : (isToday
                            ? scheme.secondaryContainer
                            : scheme.surfaceContainerHighest),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: complete
                          ? accent
                          : (isToday
                              ? scheme.primary
                              : scheme.outlineVariant),
                      width: complete ? 0 : 1.5,
                    ),
                  ),
                  child: complete
                      ? Icon(Icons.check_rounded, size: 12, color: checkColor)
                      : null,
                );
              },
            ),
            if (index != 6) const SizedBox(width: 7),
          ],
        ],
      ),
    );
  }
}
