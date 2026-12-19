import 'package:flutter/material.dart';

import '../theme.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.centerLabel,
    this.semanticsLabel,
    this.size = 96,
    this.strokeWidth = 10,
  });

  final double value;
  final String centerLabel;
  final String? semanticsLabel;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final clamped = value.clamp(0.0, 1.0).toDouble();

    return Semantics(
      label: semanticsLabel,
      value: centerLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: clamped),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          builder: (context, animated, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: animated,
                    strokeWidth: strokeWidth,
                    strokeCap: StrokeCap.round,
                    color: colors.primary,
                    backgroundColor: colors.surfaceContainerHighest,
                  ),
                ),
                child!,
              ],
            );
          },
          child: Padding(
            padding: EdgeInsets.all(strokeWidth + 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                centerLabel,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
