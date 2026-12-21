import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitAvatar extends StatelessWidget {
  const HabitAvatar({
    super.key,
    required this.habit,
    this.radius = 22,
  });

  final Habit habit;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color iconColor = isDark
        ? Color.lerp(habit.color, Colors.white, 0.35) ?? habit.color
        : habit.color;

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: habit.color.withValues(alpha: isDark ? 0.26 : 0.16),
        shape: BoxShape.circle,
      ),
      child: Icon(habit.icon, color: iconColor, size: radius),
    );
  }
}
