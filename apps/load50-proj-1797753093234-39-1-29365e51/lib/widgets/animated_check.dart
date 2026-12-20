import 'package:flutter/material.dart';

import '../theme.dart';

class AnimatedCheck extends StatelessWidget {
  const AnimatedCheck({
    super.key,
    required this.checked,
    required this.color,
    required this.checkColor,
    this.size = 40,
  });

  final bool checked;
  final Color color;
  final Color checkColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return ExcludeSemantics(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: checked ? color : Colors.transparent,
          border: checked ? null : Border.all(color: colors.outline, width: 2),
        ),
        child: AnimatedScale(
          scale: checked ? 1 : 0,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutBack,
          child: Icon(Icons.check_rounded, color: checkColor, size: size * 0.64),
        ),
      ),
    );
  }
}
