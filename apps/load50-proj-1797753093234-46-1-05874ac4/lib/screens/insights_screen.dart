import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/weekly_chart.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.state,
    required this.onGoToToday,
  });

  final HabitTrackerState state;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = state.lastSevenDays();

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Insights')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              if (!state.hasHabits)
                _EmptyInsights(onGoToToday: onGoToToday)
              else ...<Widget>[
                _WeeklySummaryCard(state: state),
                const SizedBox(height: 16),
                WeeklyChart(days: days, today: state.today),
                const SizedBox(height: 24),
                Text('Habit consistency', style: theme.textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'A gentle look at the last seven days.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: <Widget>[
                      for (var index = 0;
                          index < state.habits.length;
                          index += 1) ...<Widget>[
                        if (index > 0)
                          const Divider(indent: 72, endIndent: 16),
                        _ConsistencyRow(
                          habit: state.habits[index],
                          completed: state.completionsInLastSevenDays(
                            state.habits[index].id,
                          ),
                          streak: state.streakFor(state.habits[index].id),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onGoToToday,
                  icon: const Icon(Icons.checklist_rounded),
                  label: const Text("Review today's checklist"),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({required this.state});

  final HabitTrackerState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (state.weeklyAverage * 100).round();

    final ring = SizedBox(
      width: 94,
      height: 94,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: state.weeklyAverage,
              strokeWidth: 9,
              strokeCap: StrokeCap.round,
              backgroundColor: scheme.onPrimaryContainer.withValues(
                alpha: 0.14,
              ),
              color: scheme.onPrimaryContainer,
            ),
          ),
          Text(
            '$percent%',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'This week',
          style: theme.textTheme.titleLarge?.copyWith(
            color: scheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${state.weeklyChecks} check-ins across ${state.habits.length} habits.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onPrimaryContainer.withValues(alpha: 0.82),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _SummaryPill(
              icon: Icons.auto_awesome_rounded,
              label: state.perfectDays == 1
                  ? '1 perfect day'
                  : '${state.perfectDays} perfect days',
            ),
            _SummaryPill(
              icon: Icons.local_fire_department_rounded,
              label: state.bestStreak == 1
                  ? '1 day streak'
                  : '${state.bestStreak} day streak',
            ),
          ],
        ),
      ],
    );

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final stackVertically =
                constraints.maxWidth < 330 || textScale > 1.2;

            if (stackVertically) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(child: ring),
                  const SizedBox(height: 18),
                  details,
                ],
              );
            }

            return Row(
              children: <Widget>[
                ring,
                const SizedBox(width: 18),
                Expanded(child: details),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.onPrimaryContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: scheme.onPrimaryContainer),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsistencyRow extends StatelessWidget {
  const _ConsistencyRow({
    required this.habit,
    required this.completed,
    required this.streak,
  });

  final Habit habit;
  final int completed;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habit.glyph.accent;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(habit.glyph.icon, color: accent, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        habit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$completed of 7',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: completed / 7,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  streak == 0
                      ? 'A new streak can start today'
                      : streak == 1
                          ? '1 day streak'
                          : '$streak day streak',
                  style: theme.textTheme.bodySmall?.copyWith(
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

class _EmptyInsights extends StatelessWidget {
  const _EmptyInsights({required this.onGoToToday});

  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: <Widget>[
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.insights_rounded,
                size: 38,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Patterns will appear here',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Add a habit and check in for a few days to see your rhythm.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onGoToToday,
              icon: const Icon(Icons.today_rounded),
              label: const Text("Go to today's checklist"),
            ),
          ],
        ),
      ),
    );
  }
}
