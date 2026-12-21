import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';

class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
    super.key,
    required this.habit,
    required this.isDone,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool isDone;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final streakLabel = streak == 1 ? '1-day streak' : '$streak-day streak';
    final statusText = isDone
        ? (streak > 0 ? 'Done today · $streakLabel' : 'Done today')
        : (streak > 0
            ? '${habit.minutes} min · $streakLabel'
            : '${habit.minutes} min · Start a streak today');

    final cardColor = isDone
        ? Color.lerp(
            scheme.surfaceContainerLow,
            semantic.successContainer,
            0.55,
          )!
        : scheme.surfaceContainerLow;
    final iconBackground =
        isDone ? semantic.successContainer : scheme.secondaryContainer;
    final iconForeground =
        isDone ? semantic.onSuccessContainer : scheme.onSecondaryContainer;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onToggle,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(habit.icon.icon, size: 22, color: iconForeground),
          ),
          title: Text(habit.title, style: theme.textTheme.titleMedium),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              statusText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.3,
              ),
            ),
          ),
          trailing: Checkbox(
            value: isDone,
            onChanged: (_) => onToggle(),
            semanticLabel: '${habit.title} done',
          ),
        ),
      ),
    );
  }
}
