import 'package:flutter/material.dart';

import '../utils/date_labels.dart';

class WeekDots extends StatelessWidget {
  const WeekDots({
    super.key,
    required this.dates,
    required this.completed,
  }) : assert(dates.length == completed.length);

  final List<DateTime> dates;
  final List<bool> completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final doneCount = completed.where((done) => done).length;
    final lastIndex = dates.length - 1;

    return Semantics(
      label: 'Completed $doneCount of the last ${dates.length} days',
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var index = 0; index < dates.length; index++)
              _DayDot(
                label: weekdayInitial(dates[index]),
                done: completed[index],
                isToday: index == lastIndex,
                scheme: scheme,
                theme: theme,
              ),
          ],
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.label,
    required this.done,
    required this.isToday,
    required this.scheme,
    required this.theme,
  });

  final String label;
  final bool done;
  final bool isToday;
  final ColorScheme scheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isToday ? null : Colors.transparent,
              border: isToday
                  ? Border.all(color: scheme.primary, width: 1.5)
                  : null,
            ),
            child: Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? scheme.primary : scheme.surfaceContainerHighest,
                border: done
                    ? null
                    : Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.8),
                      ),
              ),
              child: done
                  ? Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: scheme.onPrimary,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
