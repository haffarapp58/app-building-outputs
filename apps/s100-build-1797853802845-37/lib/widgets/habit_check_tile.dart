import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import 'streak_pill.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.semantics;

    return Semantics(
      checked: done,
      button: true,
      label: '${habit.title}, ${done ? 'done' : 'not done'}',
      excludeSemantics: true,
      child: Material(
        color: done ? semantics.successContainer.withValues(alpha: 0.45) : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: done ? semantics.success.withValues(alpha: 0.45) : scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: done ? semantics.successContainer : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    habit.icon,
                    size: 24,
                    color: done ? semantics.onSuccessContainer : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      if (streak >= 2) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.local_fire_department_rounded, size: 15, color: semantics.streak),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                streak == 1 ? '1 day streak' : '$streak day streak',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: semantics.streak,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? semantics.success : Colors.transparent,
                    border: Border.all(
                      color: done ? semantics.success : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: done
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey('checked'),
                            size: 20,
                            color: semantics.onSuccess,
                          )
                        : const SizedBox(key: ValueKey('unchecked'), width: 20, height: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
