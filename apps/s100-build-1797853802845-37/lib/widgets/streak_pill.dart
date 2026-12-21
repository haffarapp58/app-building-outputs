import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StreakPill extends StatelessWidget {
  const StreakPill({super.key, required this.days, this.compact = false});

  final int days;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantics = context.semantics;
    final label = days == 1 ? '1 day streak' : '$days day streak';

    return Semantics(
      label: label,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 4 : 5),
        decoration: BoxDecoration(
          color: semantics.streakContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department_rounded, size: compact ? 14 : 16, color: semantics.streak),
            const SizedBox(width: 4),
            Text(
              '$days',
              style: theme.textTheme.labelMedium?.copyWith(
                color: semantics.streak,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
