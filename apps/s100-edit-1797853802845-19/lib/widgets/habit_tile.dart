import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/habit_color.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitAccent(context, habit.colorValue);
    final statusText = completed
        ? (streak > 0
            ? (streak == 1 ? '1 day streak' : '$streak day streak')
            : 'Checked in today')
        : (streak > 0
            ? (streak == 1 ? '1 day streak' : '$streak day streak')
            : 'Tap to check in');

    return Semantics(
      button: true,
      checked: completed,
      label: '${habit.name}, ${completed ? 'complete' : 'not complete'}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: completed
              ? scheme.primaryContainer.withValues(alpha: 0.38)
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: completed
                ? scheme.primary.withValues(alpha: 0.42)
                : scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(habit.icon, color: accent, size: 26),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(habit.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 5),
                        Row(
                          children: <Widget>[
                            Icon(
                              streak > 0
                                  ? Icons.local_fire_department_rounded
                                  : Icons.schedule_rounded,
                              size: 16,
                              color:
                                  streak > 0 ? accent : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                statusText,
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
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: completed ? scheme.primary : Colors.transparent,
                      border: Border.all(
                        color:
                            completed ? scheme.primary : scheme.outlineVariant,
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: child,
                        );
                      },
                      child: completed
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<bool>(true),
                              color: scheme.onPrimary,
                              size: 26,
                            )
                          : const SizedBox.shrink(
                              key: ValueKey<bool>(false),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
