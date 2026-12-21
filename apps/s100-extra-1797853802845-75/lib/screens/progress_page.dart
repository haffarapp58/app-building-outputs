import 'package:flutter/material.dart';

import '../state/habit_tracker.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({
    super.key,
    required this.tracker,
    required this.onOpenDay,
  });

  final HabitTracker tracker;
  final ValueChanged<int> onOpenDay;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: tracker,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final bool todayComplete = tracker.isPerfectDay(tracker.currentDay);

        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              const SliverAppBar.large(title: Text('Progress')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.list(
                  children: <Widget>[
                    _ChallengeCard(tracker: tracker),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (
                        BuildContext context,
                        BoxConstraints constraints,
                      ) {
                        final double itemWidth =
                            (constraints.maxWidth - 12) / 2;
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: <Widget>[
                            SizedBox(
                              width: itemWidth,
                              child: _StatCard(
                                icon: Icons.local_fire_department_rounded,
                                label: 'Current streak',
                                value: '${tracker.currentStreak} days',
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: _StatCard(
                                icon: Icons.emoji_events_rounded,
                                label: 'Best streak',
                                value: '${tracker.bestStreak} days',
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: _StatCard(
                                icon: Icons.verified_rounded,
                                label: 'Perfect days',
                                value: '${tracker.perfectDays}',
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: _StatCard(
                                icon: Icons.check_circle_rounded,
                                label: 'Check-ins',
                                value: '${tracker.totalCheckIns}',
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Challenge map',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Each square is one day. Tap a day to open its checklist.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ChallengeMap(tracker: tracker, onOpenDay: onOpenDay),
                    const SizedBox(height: 12),
                    const _MapLegend(),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: FilledButton.icon(
              onPressed: () => onOpenDay(tracker.currentDay),
              icon: Icon(
                todayComplete
                    ? Icons.fact_check_rounded
                    : Icons.checklist_rounded,
              ),
              label: Text(
                todayComplete ? 'Review today' : 'Check in for today',
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int dayNumber = tracker.currentDay + 1;
    final double progress = dayNumber / HabitTracker.challengeLength;
    final String startLabel =
        MaterialLocalizations.of(context).formatMediumDate(
      tracker.startDate,
    );

    return Card(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Day $dayNumber of ${HabitTracker.challengeLength}',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Started $startLabel',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${tracker.daysRemaining} days to go',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeMap extends StatelessWidget {
  const _ChallengeMap({required this.tracker, required this.onOpenDay});

  final HabitTracker tracker;
  final ValueChanged<int> onOpenDay;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: HabitTracker.challengeLength,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 10,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
          ),
          itemBuilder: (BuildContext context, int day) {
            return _DayCell(
              tracker: tracker,
              day: day,
              onOpenDay: onOpenDay,
            );
          },
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.tracker,
    required this.day,
    required this.onOpenDay,
  });

  final HabitTracker tracker;
  final int day;
  final ValueChanged<int> onOpenDay;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool future = day > tracker.currentDay;
    final bool selected = tracker.selectedDay == day;
    final bool current = tracker.currentDay == day;
    final bool perfect = tracker.isPerfectDay(day);
    final int done = tracker.doneForDay(day);
    final int total = tracker.habits.length;
    final double fraction = tracker.fractionForDay(day);

    final Color background;
    final Color foreground;
    if (future) {
      background = scheme.surfaceContainerHighest.withValues(alpha: 0.4);
      foreground = scheme.onSurfaceVariant.withValues(alpha: 0.5);
    } else if (fraction == 0) {
      background = scheme.surfaceContainerHighest;
      foreground = scheme.onSurfaceVariant;
    } else {
      background = Color.alphaBlend(
        scheme.primary.withValues(alpha: 0.25 + fraction * 0.75),
        scheme.surface,
      );
      foreground =
          ThemeData.estimateBrightnessForColor(background) == Brightness.dark
              ? Colors.white
              : Colors.black87;
    }

    final String label;
    if (future) {
      label = 'Day ${day + 1}, not started';
    } else if (total == 0) {
      label = 'Day ${day + 1}, no habits yet';
    } else {
      label = 'Day ${day + 1}, $done of $total habits complete';
    }

    final BoxBorder? border;
    if (selected) {
      border = Border.all(color: scheme.tertiary, width: 2.5);
    } else if (current) {
      border = Border.all(color: scheme.primary, width: 2);
    } else {
      border = null;
    }

    return Tooltip(
      message: label,
      child: Semantics(
        button: !future,
        selected: selected,
        label: label,
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: future ? null : () => onOpenDay(day),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: border,
              ),
              child: perfect
                  ? Icon(Icons.check_rounded, size: 16, color: foreground)
                  : Text(
                      '${day + 1}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: foreground,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapLegend extends StatelessWidget {
  const _MapLegend();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: <Widget>[
        _LegendItem(
          color: scheme.surfaceContainerHighest,
          label: 'None',
        ),
        _LegendItem(
          color: Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.5),
            scheme.surface,
          ),
          label: 'Some',
        ),
        _LegendItem(color: scheme.primary, label: 'All', showCheck: true),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.showCheck = false,
  });

  final Color color;
  final String label;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color foreground =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : Colors.black87;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(5),
          ),
          child: showCheck
              ? Icon(Icons.check_rounded, size: 12, color: foreground)
              : null,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
