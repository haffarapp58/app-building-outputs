import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggle(Habit habit) {
    HapticFeedback.selectionClick();
    store.toggle(habit);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final DateTime now = DateTime.now();
        final List<Habit> habits = store.habits;
        final int done = store.doneToday;
        final int total = store.totalHabits;

        return CustomScrollView(
          primary: false,
          key: const PageStorageKey<String>('today'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Load 14-0')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    greeting(now),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    longDate(now),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ProgressCard(done: done, total: total, progress: store.progress),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          "Today's checklist",
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (total > 0) ...<Widget>[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            '$done of $total',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (habits.isEmpty)
                    EmptyState(
                      emoji: '🌱',
                      title: 'Start with one small habit',
                      message:
                          'Your daily checklist will live here. Add a habit you can finish in a couple of minutes.',
                      actionLabel: 'Add habit',
                      onAction: () => showAddHabitSheet(context, store),
                    )
                  else ...<Widget>[
                    for (final Habit habit in habits) ...<Widget>[
                      HabitTile(
                        habit: habit,
                        date: store.today,
                        onToggle: () => _toggle(habit),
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color success = AppColors.successOf(context);
    final int percent = (progress * 100).round();

    final String message;
    if (total == 0) {
      message = 'Add a habit and your daily progress will show up here.';
    } else if (done == total) {
      message = 'All done for today, lovely work.';
    } else if (done == 0) {
      message = 'A fresh day. Check off your first habit.';
    } else {
      message = '$done of $total habits complete today.';
    }

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Daily progress',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Semantics(
              label: 'Daily progress $percent percent',
              child: SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        backgroundColor:
                            scheme.onPrimaryContainer.withValues(alpha: 0.16),
                        color: success,
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
