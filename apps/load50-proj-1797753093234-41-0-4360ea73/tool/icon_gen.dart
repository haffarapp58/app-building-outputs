import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;
const double _centerX = 512;
const double _centerY = 508;
const double _ringRadius = 268;
const double _ringStroke = 72;

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.accent,
  });

  final img.Color top;
  final img.Color bottom;
  final img.Color accent;
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 41-0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _paletteFor(name, style);

  final img.Image full = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  _drawBackground(full, palette);
  _drawSymbol(full, palette, foreground: false);

  final img.Image foreground = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, palette, foreground: true);

  final Directory outDir = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln(
    'Generated habit tracker icon for "$name" ($style) in ${outDir.path}',
  );
}

_Palette _paletteFor(String name, String style) {
  final String normalized = style.toLowerCase();
  final bool dark = normalized.contains('dark');
  final bool warm = normalized.contains('warm') ||
      normalized.contains('playful') ||
      normalized.contains('expressive');

  final List<img.Color> accents = warm
      ? <img.Color>[
          img.ColorRgba8(255, 209, 140, 255),
          img.ColorRgba8(255, 190, 214, 255),
          img.ColorRgba8(159, 243, 220, 255),
        ]
      : <img.Color>[
          img.ColorRgba8(159, 243, 220, 255),
          img.ColorRgba8(160, 222, 255, 255),
          img.ColorRgba8(255, 209, 140, 255),
        ];

  int hash = 0;
  for (final int unit in (name + style).codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }

  final img.Color accent = normalized.isEmpty || normalized.contains('modern')
      ? img.ColorRgba8(159, 243, 220, 255)
      : accents[hash % accents.length];

  return _Palette(
    top: dark ? img.ColorRgba8(0, 42, 48, 255) : img.ColorRgba8(0, 70, 74, 255),
    bottom: dark
        ? img.ColorRgba8(0, 112, 104, 255)
        : img.ColorRgba8(0, 137, 122, 255),
    accent: accent,
  );
}

void _drawBackground(img.Image image, _Palette palette) {
  for (int y = 0; y < image.height; y += 1) {
    final double t = y / (image.height - 1);
    final double eased = t * t * (3 - 2 * t);
    final img.Color row = img.ColorRgba8(
      _mix(palette.top.r, palette.bottom.r, eased),
      _mix(palette.top.g, palette.bottom.g, eased),
      _mix(palette.top.b, palette.bottom.b, eased),
      255,
    );
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: row,
      alphaBlend: false,
    );
  }

  img.fillCircle(
    image,
    x: 300,
    y: 250,
    radius: 540,
    color: img.ColorRgba8(255, 255, 255, 20),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 300,
    y: 250,
    radius: 360,
    color: img.ColorRgba8(255, 255, 255, 14),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 840,
    y: 880,
    radius: 520,
    color: img.ColorRgba8(0, 38, 42, 36),
    antialias: true,
  );
}

void _drawSymbol(
  img.Image image,
  _Palette palette, {
  required bool foreground,
}) {
  img.fillCircle(
    image,
    x: _centerX.round(),
    y: _centerY.round(),
    radius: 206,
    color: foreground
        ? img.ColorRgba8(0, 40, 42, 118)
        : img.ColorRgba8(0, 40, 42, 62),
    antialias: true,
  );

  if (!foreground) {
    _drawArc(
      image,
      radius: _ringRadius + 46,
      stroke: 10,
      color: img.ColorRgba8(255, 255, 255, 30),
      start: -math.pi / 2,
      sweep: math.pi * 2,
    );
  }

  _drawArc(
    image,
    radius: _ringRadius,
    stroke: _ringStroke,
    color: img.ColorRgba8(255, 255, 255, foreground ? 66 : 72),
    start: -math.pi / 2,
    sweep: math.pi * 2,
  );

  const double start = -math.pi / 2;
  const double sweep = math.pi * 5 / 3;
  _drawArc(
    image,
    radius: _ringRadius,
    stroke: _ringStroke,
    color: palette.accent,
    start: start,
    sweep: sweep,
  );

  final double capRadius = _ringStroke / 2 - 0.5;
  for (final double angle in <double>[start, start + sweep]) {
    img.fillCircle(
      image,
      x: (_centerX + _ringRadius * math.cos(angle)).round(),
      y: (_centerY + _ringRadius * math.sin(angle)).round(),
      radius: capRadius.round(),
      color: palette.accent,
      antialias: true,
    );
  }

  _drawCheck(image);
}

void _drawCheck(img.Image image) {
  final img.Color white = img.ColorRgba8(255, 255, 255, 255);
  const double half = 37;
  const double outer = half + 1;
  const List<List<double>> points = <List<double>>[
    <double>[382, 516],
    <double>[474, 610],
    <double>[646, 414],
  ];

  final int minX =
      (points.map((List<double> p) => p[0]).reduce(math.min) - outer)
          .floor()
          .clamp(0, image.width - 1);
  final int maxX =
      (points.map((List<double> p) => p[0]).reduce(math.max) + outer)
          .ceil()
          .clamp(0, image.width - 1);
  final int minY =
      (points.map((List<double> p) => p[1]).reduce(math.min) - outer)
          .floor()
          .clamp(0, image.height - 1);
  final int maxY =
      (points.map((List<double> p) => p[1]).reduce(math.max) + outer)
          .ceil()
          .clamp(0, image.height - 1);

  for (int y = minY; y <= maxY; y += 1) {
    for (int x = minX; x <= maxX; x += 1) {
      final double px = x + 0.5;
      final double py = y + 0.5;
      double best = double.infinity;
      for (int i = 0; i < points.length - 1; i += 1) {
        final double distance = _distanceToSegment(
          px,
          py,
          points[i][0],
          points[i][1],
          points[i + 1][0],
          points[i + 1][1],
        );
        if (distance < best) {
          best = distance;
        }
      }
      final double coverage = (half + 0.5 - best).clamp(0.0, 1.0);
      if (coverage > 0) {
        _blendPixel(image, x, y, white, coverage);
      }
    }
  }
}

double _distanceToSegment(
  double px,
  double py,
  double x1,
  double y1,
  double x2,
  double y2,
) {
  final double dx = x2 - x1;
  final double dy = y2 - y1;
  final double lengthSquared = dx * dx + dy * dy;
  if (lengthSquared == 0) {
    final double ex = px - x1;
    final double ey = py - y1;
    return math.sqrt(ex * ex + ey * ey);
  }
  double t = ((px - x1) * dx + (py - y1) * dy) / lengthSquared;
  t = t.clamp(0.0, 1.0);
  final double ex = px - (x1 + t * dx);
  final double ey = py - (y1 + t * dy);
  return math.sqrt(ex * ex + ey * ey);
}

void _drawArc(
  img.Image image, {
  required double radius,
  required double stroke,
  required img.Color color,
  required double start,
  required double sweep,
}) {
  final double half = stroke / 2;
  final double outer = radius + half + 1;
  final int minX = (_centerX - outer).floor().clamp(0, image.width - 1);
  final int maxX = (_centerX + outer).ceil().clamp(0, image.width - 1);
  final int minY = (_centerY - outer).floor().clamp(0, image.height - 1);
  final int maxY = (_centerY + outer).ceil().clamp(0, image.height - 1);
  final bool full = sweep >= math.pi * 2 - 0.000001;
  const double tau = math.pi * 2;

  for (int y = minY; y <= maxY; y += 1) {
    for (int x = minX; x <= maxX; x += 1) {
      final double dx = x + 0.5 - _centerX;
      final double dy = y + 0.5 - _centerY;
      final double distance = math.sqrt(dx * dx + dy * dy);
      final double coverage =
          (half + 0.5 - (distance - radius).abs()).clamp(0.0, 1.0);
      if (coverage <= 0) {
        continue;
      }
      if (!full) {
        final double angle = math.atan2(dy, dx);
        double delta = (angle - start) % tau;
        if (delta < 0) {
          delta += tau;
        }
        if (delta > sweep + 0.003) {
          continue;
        }
      }
      _blendPixel(image, x, y, color, coverage);
    }
  }
}

void _blendPixel(
  img.Image image,
  int x,
  int y,
  img.Color color,
  double coverage,
) {
  final double sourceAlpha = (color.a / 255.0) * coverage;
  if (sourceAlpha <= 0) {
    return;
  }
  final img.Pixel pixel = image.getPixel(x, y);
  final double destAlpha = pixel.a / 255.0;
  final double outAlpha = sourceAlpha + destAlpha * (1 - sourceAlpha);
  if (outAlpha <= 0) {
    return;
  }

  int channel(num source, num dest) {
    final double value =
        (source * sourceAlpha + dest * destAlpha * (1 - sourceAlpha)) /
            outAlpha;
    return value.round().clamp(0, 255);
  }

  image.setPixelRgba(
    x,
    y,
    channel(color.r, pixel.r),
    channel(color.g, pixel.g),
    channel(color.b, pixel.b),
    (outAlpha * 255).round().clamp(0, 255),
  );
}

int _mix(num a, num b, double t) => (a + (b - a) * t).round().clamp(0, 255);
