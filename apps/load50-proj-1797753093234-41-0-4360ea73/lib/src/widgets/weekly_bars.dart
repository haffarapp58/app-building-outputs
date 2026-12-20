import 'package:flutter/material.dart';

import '../state/habit_store.dart';

class WeeklyBars extends StatelessWidget {
  const WeeklyBars({super.key, required this.days, required this.today});

  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitStore store = HabitScope.of(context);

    return SizedBox(
      height: 104,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: days.map((DateTime day) {
          final double progress = store.dayProgress(day);
          final bool isToday =
              HabitStore.keyFor(day) == HabitStore.keyFor(today);
          final String label = _weekdayLetter(day);
          final int done = store.doneCount(day);
          final int total = store.habitCount;

          return Expanded(
            child: Semantics(
              label: '$label, $done of $total habits complete',
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Container(
                    height: 64,
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      width: 18,
                      height: 8 + 52 * progress,
                      decoration: BoxDecoration(
                        color: progress > 0
                            ? scheme.primary
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                      color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _weekdayLetter(DateTime day) {
    const List<String> letters = <String>[
      'M',
      'T',
      'W',
      'T',
      'F',
      'S',
      'S',
    ];
    return letters[day.weekday - 1];
  }
}
