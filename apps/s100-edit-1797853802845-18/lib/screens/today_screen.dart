import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_colors.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final TextTheme text = theme.textTheme;
        final DateTime today = DateTime.now();
        final List<Habit> habits = store.habits;
        final int doneCount = store.completedOn(today);
        final double fraction = habits.isEmpty ? 0 : doneCount / habits.length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            Text(
              greetingFor(today),
              style: text.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              fullDate(today),
              style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            if (habits.isEmpty)
              EmptyState(
                icon: Icons.checklist_rounded,
                title: 'Your checklist is waiting',
                message:
                    'Add your first habit and start checking off small wins each day.',
                actionLabel: 'Add your first habit',
                onAction: onAddHabit,
              )
            else ...<Widget>[
              _TodayProgressCard(
                done: doneCount,
                total: habits.length,
                fraction: fraction,
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      "Today's checklist",
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$doneCount/${habits.length} done',
                    style: text.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final Habit habit in habits)
                HabitTile(
                  habit: habit,
                  done: store.isDone(habit, today),
                  streak: store.currentStreak(habit),
                  onToggle: () {
                    HapticFeedback.selectionClick();
                    store.toggle(habit, today);
                  },
                ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onAddHabit();
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.done,
    required this.total,
    required this.fraction,
  });

  final int done;
  final int total;
  final double fraction;

  String get _message {
    if (total == 0) {
      return 'Add a habit to get started.';
    }
    if (fraction == 0) {
      return 'A fresh start. Pick one habit.';
    }
    if (fraction < 0.5) {
      return 'Nice start. Keep it going.';
    }
    if (fraction < 1) {
      return 'Almost there. One more.';
    }
    return 'All done. Great work today.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final AppColors appColors = AppColors.of(context);
    final bool complete = total > 0 && fraction >= 1;

    return Card(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            _ProgressRing(fraction: fraction),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Daily progress',
                    style: text.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$done of $total done',
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _message,
                    style: text.bodyMedium?.copyWith(
                      color: complete
                          ? appColors.success
                          : scheme.onSurfaceVariant,
                      fontWeight: complete ? FontWeight.w600 : null,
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

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final int percent = (fraction * 100).round();

    return Semantics(
      label: '$percent percent of today complete',
      excludeSemantics: true,
      child: SizedBox(
        width: 78,
        height: 78,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            SizedBox.expand(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: fraction),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (
                  BuildContext context,
                  double value,
                  Widget? child,
                ) {
                  return CircularProgressIndicator(
                    value: value,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: scheme.primary,
                  );
                },
              ),
            ),
            Text(
              '$percent%',
              style: text.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
