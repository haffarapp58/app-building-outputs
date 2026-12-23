import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.seed,
    required this.title,
    required this.subtitle,
    required this.label,
    this.radius = 14,
    this.width,
    this.height,
    this.square = false,
    this.minimal = false,
    this.showShadow = true,
    this.titleScale = 1,
  });

  final int seed;
  final String title;
  final String subtitle;
  final String label;
  final double radius;
  final double? width;
  final double? height;
  final bool square;
  final bool minimal;
  final bool showShadow;
  final double titleScale;

  @override
  Widget build(BuildContext context) {
    final palette = kCoverPalettes[seed % kCoverPalettes.length];
    final motif = (seed ~/ 17) % 8;
    final aspect = square ? 1.0 : 0.68;

    Widget art = LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite ? constraints.maxWidth : 140.0;
        final pad = (w * 0.085).clamp(5.0, 18.0);
        final titleSize = (w * 0.128 * titleScale).clamp(8.0, 31.0);
        final subSize = (w * 0.062 * titleScale).clamp(6.0, 13.0);
        final labelSize = (w * 0.052).clamp(6.0, 10.5);
        final showText = !minimal && w >= 54;
        final showLabel = showText && w >= 92;
        final showSubtitle = showText && w >= 66;

        final content = ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [palette.b, palette.a],
                  ),
                ),
              ),
              CustomPaint(painter: _CoverMotifPainter(seed: seed, motif: motif, palette: palette)),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.42, 0.72, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0.02),
                      Colors.black.withValues(alpha: 0.0),
                      Colors.black.withValues(alpha: 0.32),
                      Colors.black.withValues(alpha: 0.72),
                    ],
                  ),
                ),
              ),
              if (showLabel)
                Positioned(
                  top: pad,
                  left: pad,
                  right: pad,
                  child: Row(
                    children: [
                      Flexible(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: palette.accent.withValues(alpha: 0.45), width: 0.8),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: pad * 0.55, vertical: pad * 0.28),
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(
                                color: palette.ink,
                                fontSize: labelSize,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (showText)
                Positioned(
                  left: pad,
                  right: pad,
                  bottom: pad,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: (w * 0.2).clamp(14.0, 34.0),
                        height: 2.2,
                        decoration: BoxDecoration(color: palette.accent, borderRadius: BorderRadius.circular(2)),
                      ),
                      SizedBox(height: pad * 0.45),
                      Text(
                        title,
                        maxLines: w < 75 ? 2 : 3,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          color: palette.ink,
                          fontSize: titleSize,
                          fontWeight: FontWeight.w800,
                          height: 1.22,
                          shadows: const [Shadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 2))],
                        ),
                      ),
                      if (showSubtitle) ...[
                        SizedBox(height: pad * 0.35),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            color: palette.ink.withValues(alpha: 0.82),
                            fontSize: subSize,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );

        final card = DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 0.8),
            boxShadow: showShadow
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.42),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                      spreadRadius: -6,
                    ),
                    BoxShadow(
                      color: palette.b.withValues(alpha: 0.24),
                      blurRadius: 26,
                      offset: const Offset(0, 14),
                      spreadRadius: -8,
                    ),
                  ]
                : null,
          ),
          child: content,
        );

        return Semantics(
          label: minimal ? title : '$title، $subtitle، $label',
          image: true,
          child: ExcludeSemantics(child: card),
        );
      },
    );

    if (width != null && height != null) {
      art = SizedBox(width: width, height: height, child: art);
    } else if (width != null) {
      art = SizedBox(width: width, child: AspectRatio(aspectRatio: aspect, child: art));
    } else if (height != null) {
      art = SizedBox(height: height, child: AspectRatio(aspectRatio: aspect, child: art));
    } else {
      art = AspectRatio(aspectRatio: aspect, child: art);
    }
    return art;
  }
}

class BookCover extends StatelessWidget {
  const BookCover(
    this.book, {
    super.key,
    this.width,
    this.height,
    this.radius = 14,
    this.minimal = false,
    this.showShadow = true,
    this.titleScale = 1,
  });

  final Book book;
  final double? width;
  final double? height;
  final double radius;
  final bool minimal;
  final bool showShadow;
  final double titleScale;

  @override
  Widget build(BuildContext context) {
    return CoverArt(
      seed: book.seed,
      title: book.title,
      subtitle: book.author,
      label: book.category,
      width: width,
      height: height,
      radius: radius,
      minimal: minimal,
      showShadow: showShadow,
      titleScale: titleScale,
    );
  }
}

class PodcastArt extends StatelessWidget {
  const PodcastArt(this.podcast, {super.key, this.width, this.height, this.radius = 18, this.minimal = false});

  final Podcast podcast;
  final double? width;
  final double? height;
  final double radius;
  final bool minimal;

  @override
  Widget build(BuildContext context) {
    return CoverArt(
      seed: podcast.seed,
      title: podcast.title,
      subtitle: podcast.host,
      label: 'بودكاست',
      width: width,
      height: height,
      radius: radius,
      square: true,
      minimal: minimal,
      titleScale: 0.95,
    );
  }
}

class _CoverMotifPainter extends CustomPainter {
  const _CoverMotifPainter({required this.seed, required this.motif, required this.palette});

  final int seed;
  final int motif;
  final CoverPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final accent = palette.accent.withValues(alpha: 0.32);
    final soft = palette.accent.withValues(alpha: 0.12);
    final light = Colors.white.withValues(alpha: 0.09);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.1, w * 0.009)
      ..strokeCap = StrokeCap.round
      ..color = accent;
    final fill = Paint()..color = soft;
    final fillStrong = Paint()..color = palette.accent.withValues(alpha: 0.2);
    final whiteFill = Paint()..color = light;
    final rng = math.Random(seed + 11);

    switch (motif) {
      case 0:
        final center = Offset(w * 0.86, h * 0.13);
        for (var i = 0; i < 5; i++) {
          canvas.drawCircle(center, w * (0.16 + i * 0.09), stroke);
        }
        canvas.drawCircle(center, w * 0.07, fillStrong);
        for (var i = 0; i < 16; i++) {
          final dx = rng.nextDouble() * w * 0.55;
          final dy = h * 0.28 + rng.nextDouble() * h * 0.4;
          canvas.drawCircle(Offset(dx, dy), 0.6 + rng.nextDouble() * w * 0.012, whiteFill);
        }
      case 1:
        for (var i = 0; i < 9; i++) {
          final startX = w * (0.15 + i * 0.12);
          canvas.drawLine(Offset(startX, 0), Offset(startX - h * 0.32, h * 0.32), stroke);
        }
        canvas.drawCircle(Offset(w * 0.16, h * 0.62), w * 0.32, fill);
        canvas.drawCircle(Offset(w * 0.16, h * 0.62), w * 0.22, stroke);
      case 2:
        final center = Offset(w * 0.56, h * 0.24);
        _drawStar(canvas, center, w * 0.26, 8, w * 0.12, stroke, fill);
        _drawStar(canvas, center, w * 0.26, 8, w * 0.12, stroke, null, rotation: math.pi / 8);
        canvas.drawCircle(center, w * 0.045, fillStrong);
        for (var i = 0; i < 5; i++) {
          canvas.drawLine(Offset(w * (0.08 + i * 0.1), h * 0.5), Offset(w * (0.2 + i * 0.1), h * 0.5), stroke);
        }
      case 3:
        canvas.drawCircle(Offset(w * 0.76, h * 0.2), w * 0.15, fillStrong);
        canvas.drawCircle(Offset(w * 0.76, h * 0.2), w * 0.22, stroke);
        for (var i = 0; i < 4; i++) {
          final top = h * (0.34 + i * 0.065);
          final path = Path()
            ..moveTo(-w * 0.05, top + h * 0.09)
            ..quadraticBezierTo(w * 0.28, top - h * 0.05, w * 0.52, top + h * 0.06)
            ..quadraticBezierTo(w * 0.78, top + h * 0.15, w * 1.05, top - h * 0.02);
          canvas.drawPath(path, i.isEven ? stroke : Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(1.1, w * 0.009)
            ..color = stroke.color.withValues(alpha: 0.2));
        }
      case 4:
        final base = h * 0.56;
        for (var i = 0; i < 3; i++) {
          final archW = w * (0.34 - i * 0.07);
          final archH = h * (0.28 - i * 0.055);
          final left = w * 0.56 - archW / 2;
          final rect = Rect.fromLTWH(left, base - archH, archW, archH * 1.5);
          final path = Path()
            ..moveTo(rect.left, rect.bottom)
            ..lineTo(rect.left, rect.top + archW / 2)
            ..arcToPoint(Offset(rect.right, rect.top + archW / 2), radius: Radius.circular(archW / 2))
            ..lineTo(rect.right, rect.bottom);
          canvas.drawPath(path, i == 1 ? stroke : fill);
        }
        for (var i = 0; i < 7; i++) {
          canvas.drawCircle(Offset(w * (0.1 + i * 0.09), h * 0.13 + (i.isEven ? 0 : h * 0.05)), 1.6, fillStrong);
        }
      case 5:
        for (var r = 0; r < 4; r++) {
          for (var c = 0; c < 4; c++) {
            canvas.drawCircle(Offset(w * (0.12 + c * 0.085), h * (0.08 + r * 0.035)), 1.7, whiteFill);
          }
        }
        canvas.drawCircle(Offset(w * 0.74, h * 0.25), w * 0.2, stroke);
        canvas.drawCircle(Offset(w * 0.74, h * 0.25), w * 0.31, stroke);
        canvas.drawLine(Offset(w * 0.43, h * 0.25), Offset(w * 1.05, h * 0.25), stroke);
        canvas.drawLine(Offset(w * 0.74, h * 0.02), Offset(w * 0.74, h * 0.52), stroke);
      case 6:
        canvas.save();
        canvas.translate(w * 0.66, h * 0.22);
        canvas.rotate(-0.5);
        canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: w * 0.22), 0.5, 4.2, false, stroke..strokeWidth = math.max(2.0, w * 0.028));
        canvas.restore();
        for (var i = 0; i < 14; i++) {
          final p = Offset(w * (0.06 + rng.nextDouble() * 0.8), h * (0.04 + rng.nextDouble() * 0.38));
          canvas.drawCircle(p, 0.5 + rng.nextDouble() * 1.9, fillStrong);
        }
      default:
        canvas.save();
        canvas.translate(w * 0.72, h * 0.23);
        for (var i = 0; i < 3; i++) {
          canvas.rotate(math.pi / 8);
          final rect = Rect.fromCenter(center: Offset.zero, width: w * (0.46 - i * 0.11), height: w * (0.46 - i * 0.11));
          canvas.drawRect(rect, i == 0 ? stroke : fill);
        }
        canvas.restore();
        for (var i = 0; i < 5; i++) {
          canvas.drawLine(Offset(w * 0.08, h * (0.44 + i * 0.022)), Offset(w * 0.4, h * (0.44 + i * 0.022)), stroke);
        }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double outer, int points, double inner, Paint stroke, Paint? fill, {double rotation = 0}) {
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = rotation - math.pi / 2 + i * math.pi / points;
      final p = Offset(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    if (fill != null) canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _CoverMotifPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.motif != motif || oldDelegate.palette != palette;
}
