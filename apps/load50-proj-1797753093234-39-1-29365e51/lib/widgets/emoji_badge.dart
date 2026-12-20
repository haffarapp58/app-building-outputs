import 'package:flutter/material.dart';

import '../theme.dart';

class EmojiBadge extends StatelessWidget {
  const EmojiBadge({
    super.key,
    required this.emoji,
    required this.colorValue,
    this.size = 48,
    this.radius = 14,
  });

  final String emoji;
  final int colorValue;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Brightness brightness = Theme.of(context).brightness;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: habitTint(colorValue, brightness, colors.surfaceContainerLow),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Text(
          emoji,
          textAlign: TextAlign.center,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: size * 0.5, height: 1.0, color: colors.onSurface),
        ),
      ),
    );
  }
}
