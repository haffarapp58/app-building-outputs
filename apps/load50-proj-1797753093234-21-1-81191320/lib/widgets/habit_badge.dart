import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitBadge extends StatelessWidget {
  const HabitBadge({
    super.key,
    required this.icon,
    required this.tone,
    this.size = 48,
  });

  final HabitIcon icon;
  final HabitTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tone.background(brightness),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Icon(
        icon.iconData,
        size: size * 0.54,
        color: tone.foreground(brightness),
      ),
    );
  }
}
