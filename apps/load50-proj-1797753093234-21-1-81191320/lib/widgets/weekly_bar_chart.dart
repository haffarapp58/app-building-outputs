import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/habit_tracker.dart';
import '../utils/date_labels.dart';

class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    super.key,
    required this.days,
  });

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lastIndex = days.length - 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var index = 0; index < days.length; index++)
          Expanded(
            child: _BarColumn(
              day: days[index],
              isToday: index == lastIndex,
              scheme: scheme,
              theme: theme,
            ),
          ),
      ],
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.day,
    required this.isToday,
    required this.scheme,
    required this.theme,
  });

  final DaySummary day;
  final bool isToday;
  final ColorScheme scheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final fraction = day.total == 0 ? 0.0 : day.rate;
    final heightFactor = math.max(0.06, fraction);
    final hasCheckIns = day.completed > 0;

    return Semantics(
      container: true,
      label: '${weekdayName(day.date)}: ${day.completed} of '
          '${day.total} habits completed',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 96,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: heightFactor),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return FractionallySizedBox(
                      widthFactor: 0.58,
                      heightFactor: value,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: hasCheckIns
                              ? scheme.primary
                              : scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayInitial(day.date),
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${day.completed}/${day.total}',
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
