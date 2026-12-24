import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    this.width,
    this.height,
    this.radius,
    this.showShadow = true,
  });

  final Book book;
  final double? width;
  final double? height;
  final double? radius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final Widget cover = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double w = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : (width ?? 140);
        final double h = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : (height ?? w * 1.46);
        return _CoverFace(book: book, width: w, height: h, radius: radius);
      },
    );
    if (width != null && height != null) {
      return SizedBox(width: width, height: height, child: cover);
    }
    if (width != null) {
      return SizedBox(width: width, child: AspectRatio(aspectRatio: 0.69, child: cover));
    }
    if (height != null) {
      return SizedBox(height: height, child: AspectRatio(aspectRatio: 0.69, child: cover));
    }
    return cover;
  }
}

class _CoverFace extends StatelessWidget {
  const _CoverFace({
    required this.book,
    required this.width,
    required this.height,
    this.radius,
  });

  final Book book;
  final double width;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    const Color ink = Color(0xFFFFF6E3);
    final double r = radius ?? (width < 90 ? 10 : 14);
    final List<Color> colors = book.coverColors;
    final bool tiny = width < 54;
    final bool compact = width < 92;
    final bool showCategory = width >= 112 && height >= 158;
    final double titleSize = (width * 0.128).clamp(8.0, 23.0);
    final double padding = (width * 0.12).clamp(6.0, 16.0);
    final int seed = book.id.codeUnits.fold<int>(0, (int a, int b) => a + b);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[colors[0], colors[1], colors[2]],
          stops: const <double>[0.0, 0.52, 1.0],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: width >= 70
            ? <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.42),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r - 1),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(
              painter: _CoverArtPainter(
                ink: ink,
                seed: seed,
                colors: colors,
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: math.max(4.0, width * 0.065),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: <Color>[
                      Colors.black.withValues(alpha: 0.0),
                      Colors.black.withValues(alpha: 0.28),
                      Colors.black.withValues(alpha: 0.42),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              right: math.max(4.0, width * 0.065),
              width: 1,
              child: ColoredBox(color: Colors.white.withValues(alpha: 0.16)),
            ),
            if (!tiny)
              Positioned(
                top: width * 0.095,
                right: width * 0.125,
                child: Container(
                  width: (width * 0.22).clamp(16.0, 34.0),
                  height: (width * 0.22).clamp(16.0, 34.0),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ink.withValues(alpha: 0.32),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    book.icon,
                    color: ink,
                    size: (width * 0.12).clamp(9.0, 18.0),
                  ),
                ),
              ),
            if (showCategory)
              Positioned(
                top: padding * 0.85,
                left: padding * 0.85,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: ink.withValues(alpha: 0.22)),
                  ),
                  child: Text(
                    book.category.label,
                    style: TextStyle(
                      color: ink,
                      fontSize: (width * 0.068).clamp(7.0, 10.0),
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            if (!tiny)
              Positioned(
                left: padding * 1.05,
                right: padding * 1.35 + math.max(4.0, width * 0.065),
                bottom: padding * 0.82,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      book.title,
                      textAlign: TextAlign.right,
                      maxLines: compact ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: titleSize,
                        fontWeight: FontWeight.w800,
                        height: 1.18,
                        shadows: <Shadow>[
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.55),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    if (!compact) ...<Widget>[
                      const SizedBox(height: 6),
                      Container(
                        width: width * 0.18,
                        height: 1.5,
                        color: ink.withValues(alpha: 0.55),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        book.author,
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ink.withValues(alpha: 0.86),
                          fontSize: (width * 0.08).clamp(8.0, 12.0),
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CoverArtPainter extends CustomPainter {
  const _CoverArtPainter({
    required this.ink,
    required this.seed,
    required this.colors,
  });

  final Color ink;
  final int seed;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final int variant = seed % 3;
    final double w = size.width;
    final double h = size.height;
    final Paint soft = Paint()..color = ink.withValues(alpha: 0.075);
    final Paint stroke = Paint()
      ..color = ink.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    canvas.drawCircle(Offset(w * 0.02, h * 0.05), w * 0.52, soft);
    canvas.drawCircle(Offset(w * 0.02, h * 0.05), w * 0.38, stroke);

    if (variant == 0) {
      canvas.drawCircle(
        Offset(w * 0.16, h * 0.18),
        w * 0.24,
        Paint()
          ..color = ink.withValues(alpha: 0.08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      );
      for (int i = 0; i < 4; i++) {
        final double y = h * (0.44 + i * 0.065);
        canvas.drawLine(Offset(w * 0.08, y), Offset(w * 0.46, y - w * 0.08), stroke);
      }
    } else if (variant == 1) {
      final Path path = Path()
        ..moveTo(w * 0.1, h * 0.36)
        ..quadraticBezierTo(w * 0.4, h * 0.1, w * 0.86, h * 0.24);
      canvas.drawPath(path, stroke..strokeWidth = 1.2);
      for (int i = 0; i < 3; i++) {
        canvas.drawCircle(
          Offset(w * (0.16 + i * 0.12), h * (0.34 - i * 0.03)),
          w * 0.018,
          Paint()..color = ink.withValues(alpha: 0.3),
        );
      }
    } else {
      for (int row = 0; row < 3; row++) {
        for (int col = 0; col < 4; col++) {
          final double dx = w * (0.12 + col * 0.115);
          final double dy = h * (0.14 + row * 0.07) + col * w * 0.035;
          canvas.drawCircle(
            Offset(dx, dy),
            w * (0.016 + (row == 1 ? 0.01 : 0)),
            Paint()..color = ink.withValues(alpha: 0.18),
          );
        }
      }
    }

    canvas.drawCircle(
      Offset(w * 0.82, h * 0.2),
      w * 0.014,
      Paint()..color = ink.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      Offset(w * 0.14, h * 0.7),
      w * 0.02,
      Paint()..color = ink.withValues(alpha: 0.16),
    );
  }

  @override
  bool shouldRepaint(covariant _CoverArtPainter oldDelegate) {
    return oldDelegate.seed != seed || oldDelegate.ink != ink;
  }
}
