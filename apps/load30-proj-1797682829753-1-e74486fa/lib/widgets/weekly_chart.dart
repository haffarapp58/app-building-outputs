import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/dates.dart';

class WeeklyChart extends StatelessWidget {
  const WeeklyChart({
    super.key,
    required this.days,
    required this.counts,
    required this.totalHabits,
    required this.today,
  });

  final List<DateTime> days;
  final List<int> counts;
  final int totalHabits;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      height: 168,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: Semantics(
                label:
                    '${weekdayShort(days[i])}, ${counts[i]} of $totalHabits habits done',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            widthFactor: 0.62,
                            heightFactor: totalHabits == 0
                                ? 0.04
                                : (counts[i] / totalHabits).clamp(0.04, 1.0),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: counts[i] == 0
                                    ? scheme.surfaceContainerHighest
                                    : counts[i] >= totalHabits
                                        ? scheme.success
                                        : days[i] == today
                                            ? scheme.primary
                                            : scheme.primary.withValues(
                                                alpha: 0.55,
                                              ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        weekdayShort(days[i]),
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: days[i] == today
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                          fontWeight: days[i] == today
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${counts[i]}',
                        maxLines: 1,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
