import 'package:flutter/material.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.size,
    required this.strokeWidth,
    required this.center,
    this.trackColor,
    this.color,
    this.semanticLabel,
  });

  final double progress;
  final double size;
  final double strokeWidth;
  final Widget center;
  final Color? trackColor;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final double value = progress < 0
        ? 0.0
        : progress > 1
            ? 1.0
            : progress;
    final label = semanticLabel ??
        '${(value * 100).round()} percent of today\'s habits complete';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: 1,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  color: trackColor ?? scheme.surfaceContainerHighest,
                ),
              ),
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: value),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  builder: (context, animated, _) {
                    if (animated <= 0.001) {
                      return const SizedBox.shrink();
                    }
                    return CircularProgressIndicator(
                      value: animated,
                      strokeWidth: strokeWidth,
                      strokeCap: StrokeCap.round,
                      color: color ?? scheme.primary,
                    );
                  },
                ),
              ),
              center,
            ],
          ),
        ),
      ),
    );
  }
}
