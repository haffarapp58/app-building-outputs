import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_avatar.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: tracker,
      builder: (BuildContext context, Widget? child) {
        return _TodayView(tracker: tracker);
      },
    );
  }
}

class _TodayView extends StatelessWidget {
  const _TodayView({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int day = tracker.selectedDay;
    final bool isToday = tracker.isViewingToday;
    final List<Habit> habits = tracker.habits;
    final int done = tracker.doneForDay(day);
    final int total = habits.length;
    final bool allDone = total > 0 && done == total;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar.large(
            title: Text(isToday ? 'Today' : 'Day ${day + 1}'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Add habit',
                onPressed: () => openHabitEditor(context, tracker),
                icon: const Icon(Icons.add_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                _DayNavigator(tracker: tracker),
                const SizedBox(height: 16),
                _SummaryCard(tracker: tracker),
                const SizedBox(height: 24),
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'Your checklist is empty',
                    message:
                        'Add your first habit and start building a calmer daily routine.',
                    action: FilledButton.icon(
                      onPressed: () => openHabitEditor(context, tracker),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add your first habit'),
                    ),
                  )
                else ...<Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '$done of $total',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ChecklistCard(tracker: tracker, day: day),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: allDone
                        ? null
                        : () {
                            HapticFeedback.mediumImpact();
                            tracker.completeDay(day);
                            final ScaffoldMessengerState messenger =
                                ScaffoldMessenger.of(context);
                            messenger
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isToday
                                        ? 'Day complete. Keep the streak going.'
                                        : 'Day ${day + 1} marked complete.',
                                  ),
                                ),
                              );
                          },
                    icon: Icon(
                      allDone
                          ? Icons.check_circle_rounded
                          : Icons.done_all_rounded,
                    ),
                    label: Text(
                      allDone ? 'All habits checked' : 'Check all habits',
                    ),
                  ),
                  if (done > 0) ...<Widget>[
                    const SizedBox(height: 4),
                    TextButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        tracker.clearDay(day);
                      },
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: const Text('Clear this day'),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayNavigator extends StatelessWidget {
  const _DayNavigator({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int day = tracker.selectedDay;
    final DateTime date = tracker.dateForDay(day);
    final String dateLabel = MaterialLocalizations.of(context).formatFullDate(
      date,
    );

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton.filledTonal(
                  tooltip: 'Previous day',
                  onPressed: day > 0 ? tracker.previousDay : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        dateLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Day ${day + 1} of ${HabitTracker.challengeLength}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Next day',
                  onPressed: day < tracker.currentDay ? tracker.nextDay : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            if (!tracker.isViewingToday)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: tracker.goToToday,
                  icon: const Icon(Icons.today_rounded, size: 18),
                  label: const Text('Back to today'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int day = tracker.selectedDay;
    final int done = tracker.doneForDay(day);
    final int total = tracker.habits.length;
    final double fraction = tracker.fractionForDay(day);
    final bool perfect = tracker.isPerfectDay(day);

    final String message;
    if (total == 0) {
      message = 'Add a habit to start your checklist.';
    } else if (perfect) {
      message = 'Every habit is checked. Nicely done.';
    } else if (done == 0) {
      message = 'A fresh page. Check off one habit to begin.';
    } else {
      final int left = total - done;
      message = '$left habit${left == 1 ? '' : 's'} left for this day.';
    }

    return Card(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            _ProgressRing(fraction: fraction),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '$done of $total checked',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      _InfoPill(
                        icon: Icons.local_fire_department_rounded,
                        label: '${tracker.currentStreak} day streak',
                      ),
                      if (perfect)
                        const _InfoPill(
                          icon: Icons.verified_rounded,
                          label: 'Perfect day',
                        ),
                    ],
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

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (fraction * 100).round();

    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox.expand(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: fraction),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? child) {
                return CircularProgressIndicator(
                  value: value,
                  strokeWidth: 9,
                  strokeCap: StrokeCap.round,
                  backgroundColor: scheme.primary.withValues(alpha: 0.16),
                  color: scheme.primary,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$percent%',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  const _ChecklistCard({required this.tracker, required this.day});

  final HabitTracker tracker;
  final int day;

  @override
  Widget build(BuildContext context) {
    final List<Habit> habits = tracker.habits;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          for (int index = 0; index < habits.length; index++) ...<Widget>[
            if (index > 0) const Divider(indent: 72, endIndent: 16),
            _HabitCheckTile(tracker: tracker, habit: habits[index], day: day),
          ],
        ],
      ),
    );
  }
}

class _HabitCheckTile extends StatelessWidget {
  const _HabitCheckTile({
    required this.tracker,
    required this.habit,
    required this.day,
  });

  final HabitTracker tracker;
  final Habit habit;
  final int day;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = habit.isDone(day);

    return CheckboxListTile(
      value: done,
      onChanged: (bool? value) {
        HapticFeedback.selectionClick();
        tracker.toggleHabit(habit, day);
      },
      controlAffinity: ListTileControlAffinity.trailing,
      secondary: HabitAvatar(habit: habit),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 6, 12, 6),
      title: Text(
        habit.title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: done ? scheme.onSurfaceVariant : scheme.onSurface,
          decoration: done ? TextDecoration.lineThrough : null,
          decorationColor: scheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(
        done ? 'Completed' : 'Not checked yet',
        style: theme.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
