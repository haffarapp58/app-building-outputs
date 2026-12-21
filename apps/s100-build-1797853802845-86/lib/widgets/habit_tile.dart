import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitEmojiBadge extends StatelessWidget {
  const HabitEmojiBadge({super.key, required this.habit, this.size = 52});

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = Color(habit.colorValue);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.3 : 0.14),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Text(habit.emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final completed = habit.isCompletedOn(DateTime.now());
    final streakLabel = streak == 0
        ? 'Not started yet'
        : '$streak day${streak == 1 ? '' : 's'} in a row';

    return Semantics(
      button: true,
      label: '${habit.name}. ${completed ? 'Completed' : 'Not completed'} today.',
      child: Card(
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                HabitEmojiBadge(habit: habit),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: completed ? TextDecoration.lineThrough : null,
                          decorationColor: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            streak > 0
                                ? Icons.local_fire_department_rounded
                                : Icons.radio_button_unchecked,
                            size: 16,
                            color: streak > 0 ? scheme.primary : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streakLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: completed ? scheme.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: completed ? scheme.primary : scheme.outlineVariant,
                      width: 2,
                    ),
                  ),
                  child: completed
                      ? Icon(Icons.check_rounded, size: 22, color: scheme.onPrimary)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
