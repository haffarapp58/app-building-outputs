import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/lens_models.dart';

extension PhotoSceneX on PhotoScene {
  String get emoji {
    switch (this) {
      case PhotoScene.golden:
        return '🌅';
      case PhotoScene.coast:
        return '🌊';
      case PhotoScene.neon:
        return '🌃';
      case PhotoScene.portrait:
        return '📸';
      case PhotoScene.desert:
        return '🏜️';
      case PhotoScene.bloom:
        return '🌺';
      case PhotoScene.street:
        return '🚦';
      case PhotoScene.studio:
        return '🎞️';
    }
  }

  String get label {
    switch (this) {
      case PhotoScene.golden:
        return 'ضوء ذهبي';
      case PhotoScene.coast:
        return 'بحر';
      case PhotoScene.neon:
        return 'نيون';
      case PhotoScene.portrait:
        return 'بورتريه';
      case PhotoScene.desert:
        return 'صحراء';
      case PhotoScene.bloom:
        return 'تفاصيل';
      case PhotoScene.street:
        return 'شارع';
      case PhotoScene.studio:
        return 'ستوديو';
    }
  }

  String get category {
    switch (this) {
      case PhotoScene.golden:
      case PhotoScene.studio:
        return 'ضوء';
      case PhotoScene.coast:
      case PhotoScene.desert:
        return 'طبيعة';
      case PhotoScene.neon:
      case PhotoScene.street:
        return 'شارع';
      case PhotoScene.portrait:
        return 'بورتريه';
      case PhotoScene.bloom:
        return 'تفاصيل';
    }
  }
}

class PhotoArt extends StatelessWidget {
  const PhotoArt({
    super.key,
    required this.scene,
    this.borderRadius = BorderRadius.zero,
    this.showEmoji = true,
    this.emojiSize = 34,
    this.overlay,
  });

  final PhotoScene scene;
  final BorderRadius borderRadius;
  final bool showEmoji;
  final double emojiSize;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          RepaintBoundary(
            child: CustomPaint(painter: _ScenePainter(scene)),
          ),
          if (showEmoji)
            Positioned(
              left: 14,
              bottom: 14,
              child: ExcludeSemantics(
                child: Text(
                  scene.emoji,
                  style: TextStyle(
                    fontSize: emojiSize,
                    height: 1,
                    shadows: const <Shadow>[
                      Shadow(
                        color: Color(0x66000000),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (overlay != null) overlay!,
        ],
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.scene);

  final PhotoScene scene;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    switch (scene) {
      case PhotoScene.golden:
        _paintGolden(canvas, size, rect);
      case PhotoScene.coast:
        _paintCoast(canvas, size, rect);
      case PhotoScene.neon:
        _paintNeon(canvas, size, rect);
      case PhotoScene.portrait:
        _paintPortrait(canvas, size, rect);
      case PhotoScene.desert:
        _paintDesert(canvas, size, rect);
      case PhotoScene.bloom:
        _paintBloom(canvas, size, rect);
      case PhotoScene.street:
        _paintStreet(canvas, size, rect);
      case PhotoScene.studio:
        _paintStudio(canvas, size, rect);
    }
    _paintGrain(canvas, size);
  }

  void _fillGradient(
    Canvas canvas,
    Rect rect,
    List<Color> colors, {
    Alignment begin = Alignment.topCenter,
    Alignment end = Alignment.bottomCenter,
    List<double>? stops,
  }) {
    final Paint paint = Paint()
      ..shader = LinearGradient(
        colors: colors,
        stops: stops,
        begin: begin,
        end: end,
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  void _paintGrain(Canvas canvas, Size size) {
    final math.Random random = math.Random(19 + scene.index * 7);
    final Paint paint = Paint();
    for (int i = 0; i < 80; i++) {
      final double dx = random.nextDouble() * size.width;
      final double dy = random.nextDouble() * size.height;
      final double radius = 0.4 + random.nextDouble() * 1.1;
      paint.color =
          Colors.white.withValues(alpha: 0.02 + random.nextDouble() * 0.05);
      canvas.drawCircle(Offset(dx, dy), radius, paint);
    }
  }

  void _paintGolden(Canvas canvas, Size size, Rect rect) {
    final double w = size.width;
    final double h = size.height;
    _fillGradient(
      canvas,
      rect,
      const <Color>[
        Color(0xFF39213C),
        Color(0xFFB34845),
        Color(0xFFF0A04B),
        Color(0xFFFFD88C)
      ],
      stops: const <double>[0, 0.35, 0.68, 1],
    );

    final Offset sunCenter = Offset(w * 0.69, h * 0.38);
    final Paint glow = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          const Color(0xFFFFF2C2).withValues(alpha: 0.95),
          const Color(0xFFFFD78B).withValues(alpha: 0.35),
          const Color(0x00FFD78B),
        ],
        stops: const <double>[0, 0.45, 1],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: w * 0.5));
    canvas.drawCircle(sunCenter, w * 0.5, glow);
    canvas.drawCircle(
        sunCenter, w * 0.105, Paint()..color = const Color(0xFFFFEDB5));
    canvas.drawCircle(
      sunCenter,
      w * 0.07,
      Paint()..color = const Color(0xFFFFF7D8).withValues(alpha: 0.9),
    );

    final Path farHills = Path()
      ..moveTo(0, h * 0.65)
      ..quadraticBezierTo(w * 0.18, h * 0.55, w * 0.36, h * 0.63)
      ..quadraticBezierTo(w * 0.52, h * 0.57, w * 0.72, h * 0.66)
      ..quadraticBezierTo(w * 0.88, h * 0.6, w, h * 0.64)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(farHills,
        Paint()..color = const Color(0xFF7B2F40).withValues(alpha: 0.78));

    final Rect seaRect = Rect.fromLTRB(0, h * 0.655, w, h);
    final Paint sea = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[
          Color(0xFF7B3445),
          Color(0xFF3A1E37),
          Color(0xFF1C1228)
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(seaRect);
    canvas.drawRect(seaRect, sea);

    final Paint reflection = Paint()..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final double t = i / 11;
      final double y = h * (0.675 + t * 0.25);
      final double width =
          w * (0.2 - t * 0.15) * (0.55 + 0.45 * math.sin(i * 1.9).abs());
      reflection
        ..color = const Color(0xFFFFD592).withValues(alpha: 0.48 - t * 0.34)
        ..strokeWidth = 1.2 + t * 2.4;
      canvas.drawLine(
        Offset(sunCenter.dx - width / 2, y),
        Offset(sunCenter.dx + width / 2, y),
        reflection,
      );
    }

    final Path foreground = Path()
      ..moveTo(0, h * 0.94)
      ..quadraticBezierTo(w * 0.18, h * 0.86, w * 0.38, h * 0.92)
      ..quadraticBezierTo(w * 0.64, h * 0.99, w, h * 0.84)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(foreground, Paint()..color = const Color(0xFF160F20));

    final Offset figure = Offset(w * 0.23, h * 0.82);
    final Paint silhouette = Paint()..color = const Color(0xFF160F20);
    canvas.drawCircle(figure, w * 0.024, silhouette);
    final Path body = Path()
      ..moveTo(figure.dx - w * 0.03, h * 0.93)
      ..quadraticBezierTo(figure.dx - w * 0.03, figure.dy + h * 0.02,
          figure.dx - w * 0.014, figure.dy + h * 0.02)
      ..lineTo(figure.dx + w * 0.012, figure.dy + h * 0.02)
      ..quadraticBezierTo(figure.dx + w * 0.038, figure.dy + h * 0.055,
          figure.dx + w * 0.03, h * 0.93)
      ..close();
    canvas.drawPath(body, silhouette);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(figure.dx + w * 0.036, figure.dy + h * 0.068),
            width: w * 0.052,
            height: h * 0.036),
        Radius.circular(w * 0.008),
      ),
      silhouette,
    );

    final Paint bird = Paint()
      ..color = const Color(0xFF2A1728).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 3; i++) {
      final double bx = w * (0.16 + i * 0.075);
      final double by = h * (0.19 + i * 0.045);
      final Path wing = Path()
        ..moveTo(bx - w * 0.025, by)
        ..quadraticBezierTo(bx - w * 0.01, by - h * 0.016, bx, by)
        ..quadraticBezierTo(bx + w * 0.01, by - h * 0.016, bx + w * 0.025, by);
      canvas.drawPath(wing, bird);
    }
  }

  void _paintCoast(Canvas canvas, Size size, Rect rect) {
    final double w = size.width;
    final double h = size.height;
    _fillGradient(
      canvas,
      rect,
      const <Color>[Color(0xFF2B7C93), Color(0xFF8FD0CC), Color(0xFFFFD9A3)],
      stops: const <double>[0, 0.48, 0.63],
    );
    final Rect seaRect = Rect.fromLTRB(0, h * 0.6, w, h);
    final Paint sea = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[
          Color(0xFF39A7A0),
          Color(0xFF11727C),
          Color(0xFF083E50)
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(seaRect);
    canvas.drawRect(seaRect, sea);

    final Offset sun = Offset(w * 0.27, h * 0.34);
    canvas.drawCircle(
      sun,
      w * 0.32,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF3CB).withValues(alpha: 0.85),
            const Color(0xFFFFE3AC).withValues(alpha: 0.22),
            const Color(0x00FFE3AC),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: w * 0.32)),
    );
    canvas.drawCircle(sun, w * 0.085, Paint()..color = const Color(0xFFFFF2C8));

    final Paint cloud = Paint()..color = Colors.white.withValues(alpha: 0.3);
    for (int i = 0; i < 4; i++) {
      final double cx = w * (0.1 + i * 0.27);
      final double cy = h * (0.18 + (i.isEven ? 0.0 : 0.05));
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(cx, cy), width: w * 0.28, height: h * 0.045),
          cloud);
    }

    final Paint waveLight = Paint()
      ..color = const Color(0xFFD4F5EC).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 7; i++) {
      final double y = h * (0.66 + i * 0.048);
      final double amp = h * (0.012 + i * 0.004);
      final Path wave = Path()..moveTo(-w * 0.1, y);
      for (double x = -w * 0.1; x < w * 1.1; x += w * 0.18) {
        wave.quadraticBezierTo(x + w * 0.045, y - amp, x + w * 0.09, y);
        wave.quadraticBezierTo(x + w * 0.135, y + amp, x + w * 0.18, y);
      }
      waveLight.color =
          const Color(0xFFD4F5EC).withValues(alpha: 0.18 + i * 0.045);
      canvas.drawPath(wave, waveLight);
    }

    final Path foam = Path()
      ..moveTo(0, h * 0.82)
      ..quadraticBezierTo(w * 0.2, h * 0.78, w * 0.38, h * 0.83)
      ..quadraticBezierTo(w * 0.58, h * 0.88, w * 0.78, h * 0.81)
      ..quadraticBezierTo(w * 0.9, h * 0.78, w, h * 0.83)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
        foam, Paint()..color = const Color(0xFF0B3545).withValues(alpha: 0.75));

    final Paint rock = Paint()..color = const Color(0xFF081F2A);
    final Path rockPath = Path()
      ..moveTo(w * 0.67, h)
      ..quadraticBezierTo(w * 0.7, h * 0.83, w * 0.79, h * 0.8)
      ..quadraticBezierTo(w * 0.89, h * 0.78, w, h * 0.86)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(rockPath, rock);
    canvas.drawCircle(
      Offset(w * 0.8, h * 0.77),
      w * 0.03,
      Paint()..color = const Color(0xFF081F2A),
    );

    final Paint bird = Paint()
      ..color = const Color(0xFF164555).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 4; i++) {
      final double bx = w * (0.58 + i * 0.08);
      final double by = h * (0.2 + (i % 2) * 0.05);
      final Path wing = Path()
        ..moveTo(bx - w * 0.03, by)
        ..quadraticBezierTo(bx - w * 0.012, by - h * 0.018, bx, by)
        ..quadraticBezierTo(bx + w * 0.012, by - h * 0.018, bx + w * 0.03, by);
      canvas.drawPath(wing, bird);
    }
  }

  void _paintNeon(Canvas canvas, Size size, Rect rect) {
    final double w = size.width;
    final double h = size.height;
    _fillGradient(
      canvas,
      rect,
      const <Color>[Color(0xFF070B1C), Color(0xFF21133F), Color(0xFF0A0D18)],
      stops: const <double>[0, 0.55, 1],
    );

    final Paint building = Paint()..color = const Color(0xFF0C1024);
    final List<Rect> blocks = <Rect>[
      Rect.fromLTWH(0, h * 0.22, w * 0.24, h * 0.5),
      Rect.fromLTWH(w * 0.17, h * 0.34, w * 0.2, h * 0.38),
      Rect.fromLTWH(w * 0.68, h * 0.16, w * 0.22, h * 0.56),
      Rect.fromLTWH(w * 0.84, h * 0.3, w * 0.18, h * 0.42),
    ];
    for (final Rect block in blocks) {
      canvas.drawRect(block, building);
    }

    final Paint window = Paint()
      ..color = const Color(0xFFFFC66B).withValues(alpha: 0.72);
    for (int b = 0; b < blocks.length; b++) {
      final Rect block = blocks[b];
      for (int row = 0; row < 7; row++) {
        for (int col = 0; col < 3; col++) {
          if ((row + col + b) % 3 == 0) {
            continue;
          }
          final Rect win = Rect.fromLTWH(
            block.left + block.width * (0.15 + col * 0.27),
            block.top + block.height * (0.1 + row * 0.115),
            block.width * 0.12,
            block.height * 0.035,
          );
          window.color = (row + b).isEven
              ? const Color(0xFFFFC66B).withValues(alpha: 0.6)
              : const Color(0xFF7DE0D4).withValues(alpha: 0.45);
          canvas.drawRect(win, window);
        }
      }
    }

    final Paint glowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    final Rect signOne = Rect.fromLTWH(w * 0.11, h * 0.25, w * 0.22, h * 0.1);
    glowPaint.color = const Color(0xFFFF6B57).withValues(alpha: 0.55);
    canvas.drawRRect(
        RRect.fromRectAndRadius(signOne, const Radius.circular(10)), glowPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(signOne, const Radius.circular(10)),
      Paint()
        ..color = const Color(0xFFFF8A70)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawLine(
      Offset(signOne.left + 12, signOne.center.dy),
      Offset(signOne.right - 12, signOne.center.dy),
      Paint()
        ..color = const Color(0xFFFFD9D0)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    final Rect signTwo = Rect.fromLTWH(w * 0.74, h * 0.3, w * 0.12, h * 0.18);
    glowPaint.color = const Color(0xFFD7F171).withValues(alpha: 0.45);
    canvas.drawRRect(
        RRect.fromRectAndRadius(signTwo, const Radius.circular(16)), glowPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(signTwo, const Radius.circular(16)),
      Paint()
        ..color = const Color(0xFFD7F171)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawCircle(
      signTwo.center,
      w * 0.022,
      Paint()..color = const Color(0xFFEFFFC2),
    );

    final Rect road = Rect.fromLTRB(0, h * 0.68, w, h);
    final Paint roadPaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFF181B2D), Color(0xFF090B15)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(road);
    canvas.drawRect(road, roadPaint);

    final Paint reflection = Paint()
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    for (int i = 0; i < 14; i++) {
      final math.Random random = math.Random(31 + i);
      final double rx = w * (0.06 + random.nextDouble() * 0.88);
      final double ry = h * (0.7 + random.nextDouble() * 0.28);
      final double length = h * (0.03 + random.nextDouble() * 0.1);
      reflection
        ..color = (i.isEven ? const Color(0xFFFF7E6A) : const Color(0xFFD7F171))
            .withValues(alpha: 0.08 + random.nextDouble() * 0.12)
        ..strokeWidth = 2 + random.nextDouble() * 5;
      canvas.drawLine(
          Offset(rx, ry), Offset(rx + w * 0.012, ry + length), reflection);
    }

    final math.Random rainRandom = math.Random(57);
    final Paint rain = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 44; i++) {
      final double x = rainRandom.nextDouble() * w;
      final double y = rainRandom.nextDouble() * h * 0.9;
      final double len = h * (0.015 + rainRandom.nextDouble() * 0.035);
      canvas.drawLine(Offset(x, y), Offset(x - len * 0.3, y + len), rain);
    }

    final Path puddle = Path()
      ..moveTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.3, h * 0.84, w * 0.56, h * 0.9)
      ..quadraticBezierTo(w * 0.82, h * 0.95, w, h * 0.88)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(puddle,
        Paint()..color = const Color(0xFF25314C).withValues(alpha: 0.6));
  }

  void _paintPortrait(Canvas canvas, Size size, Rect rect) {
    final double w = size.width;
    final double h = size.height;
    _fillGradient(
      canvas,
      rect,
      const <Color>[Color(0xFFF5E7D4), Color(0xFFE1BB9B), Color(0xFFBF7E63)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final Rect archRect = Rect.fromLTWH(w * 0.2, h * 0.12, w * 0.6, h * 0.88);
    final RRect arch = RRect.fromRectAndCorners(
      archRect,
      topLeft: Radius.circular(w * 0.3),
      topRight: Radius.circular(w * 0.3),
    );
    canvas.drawRRect(
      arch,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[Color(0xFF69372E), Color(0xFF321C20)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(archRect),
    );

    final Path lightBeam = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.42, 0)
      ..lineTo(w * 0.88, h)
      ..lineTo(w * 0.25, h)
      ..close();
    canvas.drawPath(
      lightBeam,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            const Color(0xFFFFF2D8).withValues(alpha: 0.36),
            const Color(0xFFFFF2D8).withValues(alpha: 0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );

    final Paint dark = Paint()..color = const Color(0xFF201416);
    final Path shoulders = Path()
      ..moveTo(w * 0.18, h)
      ..quadraticBezierTo(w * 0.2, h * 0.7, w * 0.38, h * 0.64)
      ..lineTo(w * 0.44, h * 0.63)
      ..lineTo(w * 0.57, h * 0.63)
      ..lineTo(w * 0.63, h * 0.64)
      ..quadraticBezierTo(w * 0.81, h * 0.7, w * 0.84, h)
      ..close();
    canvas.drawPath(shoulders, dark);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(w * 0.505, h * 0.585),
            width: w * 0.12,
            height: h * 0.14),
        const Radius.circular(20),
      ),
      Paint()..color = const Color(0xFF2A1818),
    );

    final Rect face = Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.39), width: w * 0.32, height: h * 0.34);
    canvas.drawOval(face, Paint()..color = const Color(0xFF2A1717));
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * 0.47, h * 0.39),
          width: w * 0.29,
          height: h * 0.32),
      Paint()..color = const Color(0xFF3A2220),
    );

    final Paint rim = Paint()
      ..color = const Color(0xFFFFE3BA).withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(w * 0.47, h * 0.39),
          width: w * 0.29,
          height: h * 0.32),
      math.pi * 0.92,
      math.pi * 0.72,
      false,
      rim,
    );

    final Path shadowBlob = Path()
      ..moveTo(w * 0.08, h)
      ..quadraticBezierTo(w * 0.18, h * 0.82, w * 0.32, h * 0.9)
      ..lineTo(w * 0.4, h)
      ..close();
    canvas.drawPath(shadowBlob,
        Paint()..color = const Color(0xFF4C2630).withValues(alpha: 0.3));

    final Paint dust = Paint()
      ..color = const Color(0xFFFFE9C8).withValues(alpha: 0.55);
    for (int i = 0; i < 16; i++) {
      final math.Random random = math.Random(83 + i);
      canvas.drawCircle(
        Offset(w * (0.16 + random.nextDouble() * 0.5),
            h * (0.1 + random.nextDouble() * 0.42)),
        0.8 + random.nextDouble() * 2.1,
        dust,
      );
    }
  }

  void _paintDesert(Canvas canvas, Size size, Rect rect) {
    final double w = size.width;
    final double h = size.height;
    _fillGradient(
      canvas,
      rect,
      const <Color>[Color(0xFFF8D28C), Color(0xFFE77B4E), Color(0xFF9B3E3E)],
      stops: const <double>[0, 0.52, 0.68],
    );
    final Offset sun = Offset(w * 0.67, h * 0.35);
    canvas.drawCircle(sun, w * 0.09, Paint()..color = const Color(0xFFFFF0BF));
    canvas.drawCircle(
      sun,
      w * 0.36,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFE8A8).withValues(alpha: 0.6),
            const Color(0x00FFE8A8),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: w * 0.36)),
    );

    final Path duneOne = Path()
      ..moveTo(0, h * 0.64)
      ..quadraticBezierTo(w * 0.18, h * 0.52, w * 0.42, h * 0.65)
      ..quadraticBezierTo(w * 0.68, h * 0.78, w, h * 0.58)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      duneOne,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[Color(0xFFE29A5E), Color(0xFFC36A44)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTRB(0, h * 0.55, w, h)),
    );

    final Path duneTwo = Path()
      ..moveTo(0, h * 0.78)
      ..quadraticBezierTo(w * 0.3, h * 0.66, w * 0.56, h * 0.82)
      ..quadraticBezierTo(w * 0.78, h * 0.94, w, h * 0.76)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      duneTwo,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[Color(0xFFB85D3C), Color(0xFF7E392E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTRB(0, h * 0.7, w, h)),
    );

    final Path duneThree = Path()
      ..moveTo(w * 0.25, h)
      ..quadraticBezierTo(w * 0.52, h * 0.83, w, h * 0.92)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(duneThree, Paint()..color = const Color(0xFF5E2A29));

    final Paint ripple = Paint()
      ..color = const Color(0xFFFFC98A).withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 5; i++) {
      final double y = h * (0.69 + i * 0.03);
      final Path line = Path()
        ..moveTo(w * (0.08 + i * 0.11), y)
        ..quadraticBezierTo(w * (0.16 + i * 0.11), y - h * 0.015,
            w * (0.25 + i * 0.11), y + h * 0.004);
      canvas.drawPath(line, ripple);
    }

    final Offset person = Offset(w * 0.55, h * 0.77);
    final Paint silhouette = Paint()..color = const Color(0xFF431F24);
    canvas.drawCircle(person, w * 0.018, silhouette);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(person.dx, person.dy + h * 0.035),
            width: w * 0.034,
            height: h * 0.07),
        Radius.circular(w * 0.016),
      ),
      silhouette,
    );
    final Path longShadow = Path()
      ..moveTo(person.dx - w * 0.015, person.dy + h * 0.07)
      ..lineTo(person.dx + w * 0.02, person.dy + h * 0.07)
      ..lineTo(person.dx + w * 0.17, h * 0.95)
      ..lineTo(person.dx + w * 0.11, h * 0.95)
      ..close();
    canvas.drawPath(longShadow,
        Paint()..color = const Color(0xFF431F24).withValues(alpha: 0.38));
  }

  void _paintBloom(Canvas canvas, Size size, Rect rect) {
    final double w = size.width;
    final double h = size.height;
    _fillGradient(
      canvas,
      rect,
      const <Color>[Color(0xFF234D3D), Color(0xFF0E2B24), Color(0xFF071713)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final Paint bokeh = Paint();
    final math.Random random = math.Random(43);
    for (int i = 0; i < 12; i++) {
      bokeh.color =
          (i.isEven ? const Color(0xFFF7C7B9) : const Color(0xFFD7F171))
              .withValues(alpha: 0.04 + random.nextDouble() * 0.07);
      canvas.drawCircle(
        Offset(w * random.nextDouble(), h * random.nextDouble()),
        w * (0.03 + random.nextDouble() * 0.1),
        bokeh,
      );
    }

    final Paint leaf = Paint()
      ..color = const Color(0xFF3A7B5C)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 3; i++) {
      canvas.save();
      canvas.translate(w * (0.2 + i * 0.26), h * (0.76 + i * 0.045));
      canvas.rotate(-0.5 + i * 0.55);
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(0, -h * 0.1), width: w * 0.16, height: h * 0.3),
        leaf,
      );
      canvas.restore();
    }

    final Offset center = Offset(w * 0.52, h * 0.47);
    final double petalLength = w * 0.3;
    for (int i = 0; i < 8; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * math.pi * 2 / 8 + 0.18);
      final Paint petal = Paint()
        ..shader = LinearGradient(
          colors: i.isEven
              ? const <Color>[Color(0xFFFFD8CC), Color(0xFFF08F92)]
              : const <Color>[Color(0xFFFFC1B5), Color(0xFFD65C72)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCenter(
            center: Offset(0, -petalLength * 0.6),
            width: petalLength * 0.72,
            height: petalLength * 1.18));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -petalLength * 0.62),
          width: petalLength * 0.72,
          height: petalLength * 1.2,
        ),
        petal,
      );
      canvas.restore();
    }
    canvas.drawCircle(
        center, w * 0.085, Paint()..color = const Color(0xFFF6C15D));
    canvas.drawCircle(
        center, w * 0.058, Paint()..color = const Color(0xFFE89B3C));
    final Paint seed = Paint()
      ..color = const Color(0xFF7C3C15).withValues(alpha: 0.6);
    for (int i = 0; i < 14; i++) {
      final double angle = i * 2.4;
      final double radius = w * (0.012 + (i % 4) * 0.012);
      canvas.drawCircle(
        center + Offset(math.cos(angle) * radius, math.sin(angle) * radius),
        2.2,
        seed,
      );
    }

    final Offset smallCenter = Offset(w * 0.82, h * 0.23);
    for (int i = 0; i < 5; i++) {
      canvas.save();
      canvas.translate(smallCenter.dx, smallCenter.dy);
      canvas.rotate(i * math.pi * 2 / 5);
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(0, -w * 0.075), width: w * 0.07, height: w * 0.15),
        Paint()..color = const Color(0xFFF7C7B9).withValues(alpha: 0.85),
      );
      canvas.restore();
    }
    canvas.drawCircle(
        smallCenter, w * 0.03, Paint()..color = const Color(0xFFF6C15D));
  }

  void _paintStreet(Canvas canvas, Size size, Rect rect) {
    final double w = size.width;
    final double h = size.height;
    _fillGradient(
      canvas,
      rect,
      const <Color>[Color(0xFFE8D5BB), Color(0xFFD3B594), Color(0xFF8C8178)],
      stops: const <double>[0, 0.45, 0.65],
    );

    final Paint buildingPaint = Paint()..color = const Color(0xFF5A4B43);
    final List<Rect> buildings = <Rect>[
      Rect.fromLTWH(0, h * 0.2, w * 0.24, h * 0.5),
      Rect.fromLTWH(w * 0.2, h * 0.3, w * 0.2, h * 0.4),
      Rect.fromLTWH(w * 0.68, h * 0.14, w * 0.32, h * 0.56),
      Rect.fromLTWH(w * 0.56, h * 0.36, w * 0.16, h * 0.34),
    ];
    for (int i = 0; i < buildings.length; i++) {
      final Rect block = buildings[i];
      buildingPaint.color =
          i.isEven ? const Color(0xFF5E4E47) : const Color(0xFF433A37);
      canvas.drawRect(block, buildingPaint);
      final Paint window = Paint()
        ..color = (i.isEven ? const Color(0xFFFFE2A6) : const Color(0xFF9EC5CE))
            .withValues(alpha: 0.65);
      for (int row = 0; row < 5; row++) {
        for (int col = 0; col < 2; col++) {
          if ((row + col + i) % 4 == 0) {
            continue;
          }
          canvas.drawRect(
            Rect.fromLTWH(
              block.left + block.width * (0.2 + col * 0.38),
              block.top + block.height * (0.12 + row * 0.16),
              block.width * 0.18,
              block.height * 0.065,
            ),
            window,
          );
        }
      }
    }

    final Rect road = Rect.fromLTRB(0, h * 0.66, w, h);
    final Paint roadPaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFF4B4A4F), Color(0xFF25262C)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(road);
    canvas.drawRect(road, roadPaint);

    canvas.drawLine(
      Offset(0, h * 0.665),
      Offset(w, h * 0.665),
      Paint()
        ..color = const Color(0xFFEDE1CE)
        ..strokeWidth = 3,
    );

    final Paint stripe = Paint()
      ..color = const Color(0xFFF6EEDD).withValues(alpha: 0.85);
    for (int i = 0; i < 5; i++) {
      final double t = i / 4;
      final double yTop = h * (0.7 + t * 0.24);
      final double yBottom = yTop + h * 0.045;
      final double inset = w * (0.36 - t * 0.3);
      final Path band = Path()
        ..moveTo(w * 0.5 - inset, yBottom)
        ..lineTo(w * 0.5 - inset + w * 0.03, yTop)
        ..lineTo(w * 0.5 + inset - w * 0.03, yTop)
        ..lineTo(w * 0.5 + inset, yBottom)
        ..close();
      canvas.drawPath(band, stripe);
    }

    final Offset signal = Offset(w * 0.84, h * 0.42);
    final Paint pole = Paint()
      ..color = const Color(0xFF2A292D)
      ..strokeWidth = w * 0.018
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(signal, Offset(w * 0.84, h * 0.68), pole);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: signal, width: w * 0.085, height: h * 0.23),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFF252429),
    );
    canvas.drawCircle(signal + Offset(0, -h * 0.068), w * 0.018,
        Paint()..color = const Color(0xFF5B2A27));
    canvas.drawCircle(signal + Offset(0, h * 0.0), w * 0.018,
        Paint()..color = const Color(0xFF5C4A25));
    canvas.drawCircle(
      signal + Offset(0, h * 0.068),
      w * 0.02,
      Paint()
        ..color = const Color(0xFFB8F07C)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(signal + Offset(0, h * 0.068), w * 0.016,
        Paint()..color = const Color(0xFFE4FFB6));

    final Path shadow = Path()
      ..moveTo(w * 0.84, h * 0.68)
      ..lineTo(w * 0.87, h * 0.68)
      ..lineTo(w * 0.98, h)
      ..lineTo(w * 0.8, h)
      ..close();
    canvas.drawPath(shadow,
        Paint()..color = const Color(0xFF111318).withValues(alpha: 0.3));
  }

  void _paintStudio(Canvas canvas, Size size, Rect rect) {
    final double w = size.width;
    final double h = size.height;
    _fillGradient(
      canvas,
      rect,
      const <Color>[Color(0xFFF0E8DC), Color(0xFFD8CBBB), Color(0xFFAA9D92)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final Rect softbox = Rect.fromLTWH(w * 0.62, h * 0.08, w * 0.3, h * 0.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(softbox, const Radius.circular(12)),
      Paint()
        ..color = const Color(0xFFFFF5DD)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(softbox, const Radius.circular(12)),
      Paint()..color = const Color(0xFFFFFBF0),
    );
    canvas.drawLine(
      Offset(w * 0.77, h * 0.26),
      Offset(w * 0.77, h * 0.42),
      Paint()
        ..color = const Color(0xFF5A504C)
        ..strokeWidth = 4,
    );
    canvas.drawLine(
      Offset(w * 0.77, h * 0.42),
      Offset(w * 0.72, h * 0.54),
      Paint()
        ..color = const Color(0xFF5A504C)
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      Offset(w * 0.77, h * 0.42),
      Offset(w * 0.82, h * 0.54),
      Paint()
        ..color = const Color(0xFF5A504C)
        ..strokeWidth = 3,
    );

    final Path beam = Path()
      ..moveTo(softbox.left, softbox.bottom)
      ..lineTo(softbox.right, softbox.bottom)
      ..lineTo(w * 0.86, h * 0.9)
      ..lineTo(w * 0.3, h * 0.9)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            const Color(0xFFFFF4D9).withValues(alpha: 0.38),
            const Color(0xFFFFF4D9).withValues(alpha: 0),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );

    final Offset lensCenter = Offset(w * 0.44, h * 0.57);
    final double lensRadius = w * 0.24;
    canvas.drawCircle(
      lensCenter,
      lensRadius * 1.3,
      Paint()..color = const Color(0xFF2B2A2D).withValues(alpha: 0.28),
    );
    canvas.drawCircle(
        lensCenter, lensRadius, Paint()..color = const Color(0xFF2A292C));
    canvas.drawCircle(lensCenter, lensRadius * 0.86,
        Paint()..color = const Color(0xFF504B4E));
    canvas.drawCircle(
      lensCenter,
      lensRadius * 0.7,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[
            Color(0xFF8CC5D9),
            Color(0xFF3A4C8C),
            Color(0xFF17182F),
          ],
          center: Alignment(-0.3, -0.35),
          radius: 1.05,
        ).createShader(
            Rect.fromCircle(center: lensCenter, radius: lensRadius * 0.7)),
    );
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFFDAD4C8).withValues(alpha: 0.45);
    canvas.drawCircle(lensCenter, lensRadius * 0.55, ring);
    canvas.drawCircle(lensCenter, lensRadius * 0.34, ring);

    final Path glint = Path()
      ..moveTo(
          lensCenter.dx - lensRadius * 0.45, lensCenter.dy - lensRadius * 0.28)
      ..quadraticBezierTo(
          lensCenter.dx - lensRadius * 0.28,
          lensCenter.dy - lensRadius * 0.5,
          lensCenter.dx,
          lensCenter.dy - lensRadius * 0.5);
    canvas.drawPath(
      glint,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      lensCenter + Offset(lensRadius * 0.34, lensRadius * 0.32),
      lensRadius * 0.1,
      Paint()..color = const Color(0xFFF6C15D).withValues(alpha: 0.8),
    );

    final Path floor = Path()
      ..moveTo(0, h * 0.9)
      ..quadraticBezierTo(w * 0.5, h * 0.85, w, h * 0.9)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(floor,
        Paint()..color = const Color(0xFF3D3738).withValues(alpha: 0.55));
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) {
    return oldDelegate.scene != scene;
  }
}
