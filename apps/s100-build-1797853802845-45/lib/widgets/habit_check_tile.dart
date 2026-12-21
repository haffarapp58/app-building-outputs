import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_labels.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.today,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool completed = habit.isCompletedOn(today);
    final int streak = habit.currentStreak(today);

    return CheckboxListTile(
      value: completed,
      onChanged: (_) => onToggle(),
      controlAffinity: ListTileControlAffinity.trailing,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      tileColor: scheme.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      checkboxShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      secondary: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          shape: BoxShape.circle,
        ),
        child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
      ),
      title: Text(
        habit.name,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: completed ? scheme.onSurfaceVariant : scheme.onSurface,
          decoration: completed ? TextDecoration.lineThrough : null,
          decorationColor: scheme.onSurfaceVariant,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          streak > 0 ? '${pluralize(streak, 'day')} streak' : 'A fresh start',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
