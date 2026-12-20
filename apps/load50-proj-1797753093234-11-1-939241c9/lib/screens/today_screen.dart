import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime.now();
    final habits = store.habits;
    final done = store.completedCount(today);

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                _formatDate(today),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _ProgressCard(done: done, total: habits.length),
              const SizedBox(height: 24),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.checklist_rtl,
                  title: 'A fresh start',
                  message:
                      'Add your first habit and start checking off each day.',
                  actionLabel: 'Add your first habit',
                  onAction: () => showAddHabitSheet(context, store),
                )
              else ...<Widget>[
                Text('Daily checklist', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                for (final habit in habits) ...<Widget>[
                  _HabitCheckTile(
                    habit: habit,
                    today: today,
                    store: store,
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => showAddHabitSheet(context, store),
                  icon: const Icon(Icons.add),
                  label: const Text('Add habit'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    const weekdays = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = total == 0 ? 0.0 : done / total;
    final allDone = total > 0 && done == total;
    final title = total == 0
        ? 'Build your routine'
        : allDone
            ? 'All done for today'
            : "Today's progress";
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                allDone ? Icons.celebration_outlined : Icons.today_outlined,
                color: scheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title, style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            total == 0 ? 'No habits yet' : '$done of $total habits complete',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitCheckTile extends StatelessWidget {
  const _HabitCheckTile({
    required this.habit,
    required this.today,
    required this.store,
  });

  final Habit habit;
  final DateTime today;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isCompletedOn(today);
    final streak = store.streak(habit, today);
    return Material(
      color: done ? scheme.primaryContainer : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          store.toggle(habit, today);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: done
                      ? scheme.primary.withValues(alpha: 0.16)
                      : scheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  habit.icon,
                  color: done ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      streak > 0 ? '$streak day streak' : 'Start a streak today',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: done
                            ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _CheckBadge(done: done),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckBadge extends StatelessWidget {
  const _CheckBadge({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: done ? scheme.primary : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: done ? scheme.primary : scheme.outline,
          width: 2,
        ),
      ),
      child: done
          ? Icon(Icons.check, size: 20, color: scheme.onPrimary)
          : null,
    );
  }
}
