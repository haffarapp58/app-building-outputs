import 'dart:math' as math;

import 'package:flutter/material.dart';

class CelebrationBurst extends StatefulWidget {
  const CelebrationBurst({super.key});

  @override
  State<CelebrationBurst> createState() => _CelebrationBurstState();
}

class _CelebrationBurstState extends State<CelebrationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _BurstPainter(_controller),
        size: Size.infinite,
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static const List<Color> _colors = [
    Color(0xFFF0C36A),
    Color(0xFFD9A441),
    Color(0xFF6FC7C0),
    Color(0xFFE1738A),
    Color(0xFFB58CF0),
    Color(0xFFF6E7C1),
    Color(0xFF7FD1A3),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t == 0 || t >= 1) return;
    final random = math.Random(20240407);
    final center = Offset(size.width / 2, size.height * 0.36);
    final maxRadius = math.max(size.width, size.height) * 0.62;
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < 130; i++) {
      final angle = random.nextDouble() * math.pi * 2;
      final speed = 0.35 + random.nextDouble() * 0.65;
      final distance = maxRadius * speed * Curves.easeOutCubic.transform(t);
      final gravity = 140 * t * t * (0.5 + random.nextDouble());
      final x = center.dx + math.cos(angle) * distance;
      final y = center.dy + math.sin(angle) * distance + gravity;
      final width = 4 + random.nextDouble() * 7;
      final height = 8 + random.nextDouble() * 12;
      final spin = random.nextDouble() * math.pi * 2 + t * 9 * (random.nextBool() ? 1 : -1);
      final color = _colors[random.nextInt(_colors.length)];
      final fade = t < 0.72 ? 1.0 : (1 - (t - 0.72) / 0.28).clamp(0.0, 1.0);
      paint.color = color.withValues(alpha: fade);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(spin);
      if (i % 5 == 0) {
        canvas.drawCircle(Offset.zero, width * 0.7, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: width, height: height),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) => false;
}
