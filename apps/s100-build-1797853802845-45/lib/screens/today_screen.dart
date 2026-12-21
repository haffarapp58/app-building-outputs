import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';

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
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final DateTime now = DateTime.now();
        final List<Habit> habits = store.habits;
        final int completed = store.completedToday;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            Text(
              longDateLabel(now),
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              greetingForHour(now.hour),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _TodayProgressCard(store: store),
            const SizedBox(height: 24),
            if (habits.isEmpty)
              EmptyState(
                emoji: '🌱',
                title: 'Start a tiny habit',
                message:
                    'Pick one small action you can repeat. Your daily checklist will grow from there.',
                actionLabel: 'Create your first habit',
                onAction: onAddHabit,
              )
            else ...<Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      "Today's checklist",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (completed > 0)
                    TextButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        store.clearToday();
                      },
                      child: const Text('Reset'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              for (final Habit habit in habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: HabitCheckTile(
                    habit: habit,
                    today: now,
                    onToggle: () {
                      HapticFeedback.selectionClick();
                      store.toggleHabit(habit.id);
                    },
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onAddHabit,
                  icon: const Icon(Icons.add),
                  label: const Text('Add habit'),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppColors appColors = context.appColors;
    final int total = store.habits.length;
    final int completed = store.completedToday;
    final bool allDone = store.allDoneToday;
    final double progress = store.todayProgress;

    final String headline = total == 0
        ? 'A blank slate'
        : allDone
            ? 'All done for today'
            : '$completed of $total complete';
    final String support = total == 0
        ? 'Add a habit to begin.'
        : allDone
            ? 'A full checklist. Enjoy the calm.'
            : completed == 0
                ? 'One small step is enough to start.'
                : '${pluralize(total - completed, 'habit')} left. One step at a time.';

    return Semantics(
      label: total == 0
          ? 'No habits yet'
          : '$completed of $total habits complete today',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    headline,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    support,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: allDone ? appColors.success : scheme.primary,
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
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
