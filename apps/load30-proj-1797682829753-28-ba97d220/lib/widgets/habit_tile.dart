import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.streak,
    required this.onToggle,
    required this.onDismissed,
  });

  final Habit habit;
  final bool isCompleted;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback onDismissed;

  String get _streakLabel {
    if (streak == 0) {
      return 'No streak yet';
    }
    if (streak == 1) {
      return '1 day streak';
    }
    return '$streak day streak';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color success = successColor(scheme);
    final BorderRadius radius = BorderRadius.circular(16);

    return Dismissible(
      key: ValueKey<String>('habit-${habit.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: radius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.delete_outline_rounded,
              color: scheme.onErrorContainer,
            ),
            const SizedBox(width: 8),
            Text(
              'Delete',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          _MetaLabel(
                            icon: isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            text: isCompleted ? 'Done today' : 'Not done yet',
                            iconColor: isCompleted
                                ? success
                                : scheme.onSurfaceVariant,
                            textColor: isCompleted
                                ? success
                                : scheme.onSurfaceVariant,
                            fontWeight: isCompleted
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                          _MetaLabel(
                            icon: Icons.local_fire_department_rounded,
                            text: _streakLabel,
                            iconColor: streak > 0
                                ? scheme.tertiary
                                : scheme.onSurfaceVariant,
                            textColor: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? scheme.primary : Colors.transparent,
                    border: Border.all(
                      color: isCompleted ? scheme.primary : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: isCompleted
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey<String>('check'),
                            size: 20,
                            color: scheme.onPrimary,
                          )
                        : const SizedBox.shrink(
                            key: ValueKey<String>('empty'),
                          ),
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

class _MetaLabel extends StatelessWidget {
  const _MetaLabel({
    required this.icon,
    required this.text,
    required this.iconColor,
    required this.textColor,
    required this.fontWeight,
  });

  final IconData icon;
  final String text;
  final Color iconColor;
  final Color textColor;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    final TextStyle? base = Theme.of(context).textTheme.bodySmall;
    return Wrap(
      spacing: 4,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Icon(icon, size: 16, color: iconColor),
        Text(
          text,
          style: base?.copyWith(color: textColor, fontWeight: fontWeight),
        ),
      ],
    );
  }
}
