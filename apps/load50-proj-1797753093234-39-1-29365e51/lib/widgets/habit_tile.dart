import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import '../utils/dates.dart';
import 'animated_check.dart';
import 'emoji_badge.dart';

class TodayHabitTile extends StatelessWidget {
  const TodayHabitTile({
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
    final ColorScheme colors = context.colors;
    final TextTheme texts = context.texts;
    final AppSemanticColors semantic = context.semantic;
    final bool dark = context.isDark;
    final Color background = done
        ? Color.alphaBlend(
            semantic.success.withValues(alpha: dark ? 0.16 : 0.10),
            colors.surfaceContainerLow,
          )
        : colors.surfaceContainerLow;
    final Color borderColor = done
        ? semantic.success.withValues(alpha: dark ? 0.5 : 0.4)
        : colors.outlineVariant.withValues(alpha: 0.45);
    final String streakText = streak > 0 ? streakLabel(streak) : 'Start a streak today';

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. $streakText.',
      hint: done ? 'Done today. Double tap to undo.' : 'Not done yet. Double tap to check off.',
      excludeSemantics: true,
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
              child: Row(
                children: <Widget>[
                  EmojiBadge(emoji: habit.emoji, colorValue: habit.colorValue, size: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: texts.titleMedium?.copyWith(
                            color: done ? colors.onSurfaceVariant : colors.onSurface,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 16,
                              color: streak > 0
                                  ? semantic.streak
                                  : colors.onSurfaceVariant.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 2),
                            Flexible(
                              child: Text(
                                streakText,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: texts.labelMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedCheck(
                    checked: done,
                    color: semantic.success,
                    checkColor: semantic.onSuccess,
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
