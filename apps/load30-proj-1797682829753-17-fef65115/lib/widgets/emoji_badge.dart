import 'package:flutter/material.dart';

import '../theme.dart';

class EmojiBadge extends StatelessWidget {
  const EmojiBadge({
    super.key,
    required this.emoji,
    this.size = 44,
    this.backgroundColor,
  });

  final String emoji;
  final double size;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor ?? colors.secondaryContainer,
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: size * 0.5, height: 1),
        ),
      ),
    );
  }
}
