import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import 'habit_badge.dart';

class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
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
    final brightness = theme.brightness;

    final foreground = completed ? scheme.onPrimaryContainer : scheme.onSurface;
    final foregroundSoft =
        completed ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    final streakLabel = streak == 0
        ? 'No streak yet'
        : streak == 1
            ? '1 day in a row'
            : '$streak days in a row';

    void handleToggle() {
      if (completed) {
        HapticFeedback.selectionClick();
      } else {
        HapticFeedback.lightImpact();
      }
      onToggle();
    }

    return Semantics(
      key: ValueKey('habit-tile-${habit.id}'),
      button: true,
      toggled: completed,
      label: '${habit.name}. '
          '${completed ? 'Completed today' : 'Not completed today'}. '
          '$streakLabel.',
      hint: completed ? 'Double tap to uncheck' : 'Double tap to check off',
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: completed
                ? scheme.primaryContainer
                : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: completed
                  ? Colors.transparent
                  : scheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: handleToggle,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 76),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Row(
                    children: [
                      HabitBadge(
                        icon: habit.icon,
                        tone: habit.tone,
                        size: 48,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              habit.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: foreground,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  streak > 0
                                      ? Icons.local_fire_department_rounded
                                      : Icons.local_fire_department_outlined,
                                  size: 16,
                                  color: streak > 0
                                      ? AppColors.streak(brightness)
                                      : foregroundSoft,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    streakLabel,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(color: foregroundSoft),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: completed
                              ? scheme.primary
                              : scheme.surfaceContainerHighest,
                          border: Border.all(
                            color: completed ? scheme.primary : scheme.outline,
                            width: 2,
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                          child: completed
                              ? Icon(
                                  Icons.check_rounded,
                                  key: const ValueKey<String>('checked'),
                                  size: 22,
                                  color: scheme.onPrimary,
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey<String>('unchecked'),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
