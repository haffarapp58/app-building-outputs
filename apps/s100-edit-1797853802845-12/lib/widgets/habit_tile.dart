import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.appColors;

    final background = completed
        ? semantic.successContainer
        : scheme.surfaceContainerLow;
    final foreground = completed
        ? semantic.onSuccessContainer
        : scheme.onSurface;
    final leadingBackground = completed
        ? semantic.success
        : scheme.primaryContainer;
    final leadingForeground = completed
        ? semantic.onSuccess
        : scheme.onPrimaryContainer;

    return Semantics(
      container: true,
      button: true,
      checked: completed,
      excludeSemantics: true,
      label:
          '${habit.title}, ${completed ? 'complete for today' : 'not complete'}',
      child: Card(
        color: background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: completed
                ? semantic.success.withValues(alpha: 0.45)
                : scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: leadingBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(habit.icon, color: leadingForeground, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        completed ? 'Complete for today' : 'Tap to check off',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: completed
                              ? semantic.onSuccessContainer.withValues(
                                  alpha: 0.78,
                                )
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    completed
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    key: ValueKey<bool>(completed),
                    size: 30,
                    color: completed
                        ? semantic.success
                        : scheme.onSurfaceVariant,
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
