import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  void _toggle(Habit habit) {
    final bool wasCompleted = habit.isCompletedOn(store.today);
    HapticFeedback.selectionClick();
    store.toggleHabit(habit);
    if (!wasCompleted) {
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        if (store.isLoading) {
          return const LoadingSkeleton(title: 'Load 9-1');
        }
        if (store.error != null) {
          return MessagePage(
            title: 'Load 9-1',
            child: ErrorState(
              message: store.error!,
              onRetry: store.retryHydration,
            ),
          );
        }

        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final DateTime now = DateTime.now();
        final List<Habit> habits = store.habits;
        final int done = store.completedToday;
        final int total = habits.length;
        final bool allDone = total > 0 && done == total;

        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Load 9-1'),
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
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          formatLongDate(now),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (total == 0)
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'Your checklist is ready',
                      message:
                          'Add your first daily habit and it will show up here, ready to check off each day.',
                      actionLabel: 'Add your first habit',
                      onAction: onAddHabit,
                    )
                  else ...<Widget>[
                    _TodaySummaryCard(
                      done: done,
                      total: total,
                      progress: store.todayRate,
                      allDone: allDone,
                    ),
                    const SizedBox(height: 28),
                    SectionHeader(
                      title: 'Daily checklist',
                      trailing: _CountChip(
                        label: '$done of $total done',
                        complete: allDone,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits) ...<Widget>[
                      HabitCheckTile(
                        habit: habit,
                        completed: habit.isCompletedOn(store.today),
                        streak: store.streakFor(habit),
                        onToggle: () => _toggle(habit),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add another habit'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const _GentleReminder(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TodaySummaryCard extends StatelessWidget {
  const _TodaySummaryCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.allDone,
  });

  final int done;
  final int total;
  final double progress;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppPalette palette = AppPalette.of(context);
    final int percent = (progress * 100).round();

    final String title;
    final String message;
    if (allDone) {
      title = 'All done for today';
      message = 'Every habit is checked off. Enjoy the momentum.';
    } else if (done == 0) {
      title = 'A fresh start';
      message = 'Check off your first habit whenever you are ready.';
    } else {
      title = 'Keep going';
      message = "You're $percent% through today's checklist.";
    }

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surface.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      allDone ? 'COMPLETE' : 'TODAY',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer.withValues(alpha: 0.86),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ProgressRing(
              value: progress,
              completed: done,
              total: total,
              size: 98,
              color: allDone ? palette.success : scheme.primary,
              backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.12),
              labelColor: scheme.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.label, required this.complete});

  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppPalette palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: complete
            ? palette.successContainer
            : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: complete
              ? palette.onSuccessContainer
              : scheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _GentleReminder extends StatelessWidget {
  const _GentleReminder();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          Icons.tips_and_updates_outlined,
          size: 20,
          color: scheme.tertiary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Small steps add up. If you miss a day, simply begin again tomorrow.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
