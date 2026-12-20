import 'dart:math' as math;

import 'package:flutter/material.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.done,
    required this.total,
    required this.color,
    required this.trackColor,
    required this.labelColor,
    this.dimension = 112,
    this.strokeWidth = 10,
  });

  final double progress;
  final int done;
  final int total;
  final Color color;
  final Color trackColor;
  final Color labelColor;
  final double dimension;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final clamped = progress.clamp(0.0, 1.0);
    return Semantics(
      label: "Today's progress",
      value: '$done of $total habits done',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: dimension,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: clamped),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return CustomPaint(
                painter: ProgressRingPainter(
                  progress: value,
                  color: color,
                  trackColor: trackColor,
                  strokeWidth: strokeWidth,
                ),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(dimension * 0.17),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(clamped * 100).round()}%',
                            style: text.titleLarge?.copyWith(
                              color: labelColor,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'done',
                            style: text.labelSmall?.copyWith(
                              color: labelColor.withValues(alpha: 0.82),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class ProgressRingPainter extends CustomPainter {
  const ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
