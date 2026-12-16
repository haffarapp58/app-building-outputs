import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const double _size = 1024;
const double _cx = 512;
const double _cy = 512;

class _Point {
  const _Point(this.x, this.y);

  final double x;
  final double y;
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
        'Usage: dart run tool/icon_gen.dart <display name> <design style>');
    exitCode = 64;
    return;
  }
  final String name = args[0];
  final String style = args[1];
  final int seed = _seedFor(name, style);
  final List<List<_Point>> blades = _buildBlades(_cx, _cy, 0);

  final img.Image icon = img.Image(width: 1024, height: 1024, numChannels: 4);
  _paintBackground(icon, seed);
  _paintSymbol(icon, blades);

  final img.Image foreground =
      img.Image(width: 1024, height: 1024, numChannels: 4);
  _paintSymbol(foreground, blades);

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);
  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated LensFlow launcher icon for $name ($style).');
}

int _seedFor(String name, String style) {
  int hash = 2166136261;
  for (final int unit in '$name|$style'.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

double _clamp01(double value) => value < 0 ? 0 : (value > 1 ? 1 : value);

_Rgb _lerpRgb(_Rgb a, _Rgb b, double t) {
  final double k = _clamp01(t);
  return _Rgb(
    (a.r + (b.r - a.r) * k).round(),
    (a.g + (b.g - a.g) * k).round(),
    (a.b + (b.b - a.b) * k).round(),
  );
}

void _blendPixel(
    img.Image image, int x, int y, int r, int g, int b, double alpha) {
  if (x < 0 || y < 0 || x >= image.width || y >= image.height) {
    return;
  }
  final double a = _clamp01(alpha);
  if (a <= 0) {
    return;
  }
  if (a >= 1) {
    image.setPixelRgba(x, y, r, g, b, 255);
    return;
  }
  final img.Pixel base = image.getPixel(x, y);
  final double baseAlpha = base.a / 255.0;
  final double outAlpha = a + baseAlpha * (1 - a);
  if (outAlpha <= 0.0001) {
    image.setPixelRgba(x, y, 0, 0, 0, 0);
    return;
  }
  final int outR =
      ((r * a + base.r * baseAlpha * (1 - a)) / outAlpha).round().clamp(0, 255);
  final int outG =
      ((g * a + base.g * baseAlpha * (1 - a)) / outAlpha).round().clamp(0, 255);
  final int outB =
      ((b * a + base.b * baseAlpha * (1 - a)) / outAlpha).round().clamp(0, 255);
  image.setPixelRgba(
      x, y, outR, outG, outB, (outAlpha * 255).round().clamp(0, 255));
}

void _paintBackground(img.Image image, int seed) {
  const _Rgb topLeft = _Rgb(38, 28, 39);
  const _Rgb topRight = _Rgb(20, 20, 32);
  const _Rgb bottomLeft = _Rgb(19, 18, 28);
  const _Rgb bottomRight = _Rgb(8, 9, 14);
  const _Rgb coral = _Rgb(255, 96, 68);
  const _Rgb lime = _Rgb(215, 241, 113);
  const _Rgb cream = _Rgb(255, 244, 228);

  for (int y = 0; y < image.height; y++) {
    final double ny = y / (image.height - 1);
    for (int x = 0; x < image.width; x++) {
      final double nx = x / (image.width - 1);
      final _Rgb top = _lerpRgb(topLeft, topRight, nx);
      final _Rgb bottom = _lerpRgb(bottomLeft, bottomRight, nx);
      _Rgb color = _lerpRgb(top, bottom, ny);

      final double coralDist = math.sqrt(
        math.pow((nx - 0.27) / 0.58, 2) + math.pow((ny - 0.22) / 0.58, 2),
      );
      final double coralGlow =
          math.pow(_clamp01(1 - coralDist), 2.1).toDouble() * 0.34;
      color = _lerpRgb(color, coral, coralGlow);

      final double limeDist = math.sqrt(
        math.pow((nx - 0.82) / 0.46, 2) + math.pow((ny - 0.84) / 0.46, 2),
      );
      final double limeGlow =
          math.pow(_clamp01(1 - limeDist), 2.2).toDouble() * 0.16;
      color = _lerpRgb(color, lime, limeGlow);

      final double dx = x - _cx;
      final double dy = y - _cy;
      final double radius = math.sqrt(dx * dx + dy * dy);
      final double vignette = _clamp01((radius - 420) / 330);
      final double darken = 1 - vignette * 0.26;
      int r = (color.r * darken).round();
      int g = (color.g * darken).round();
      int b = (color.b * darken).round();
      double alpha = 1;

      if ((radius - 356).abs() < 1.3) {
        final double blend = 0.11;
        r = (r + (cream.r - r) * blend).round();
        g = (g + (cream.g - g) * blend).round();
        b = (b + (cream.b - b) * blend).round();
      } else if ((radius - 394).abs() < 1.0) {
        final double blend = 0.07;
        r = (r + (cream.r - r) * blend).round();
        g = (g + (cream.g - g) * blend).round();
        b = (b + (cream.b - b) * blend).round();
      } else if ((radius - 438).abs() < 0.8) {
        final double blend = 0.04;
        r = (r + (cream.r - r) * blend).round();
        g = (g + (cream.g - g) * blend).round();
        b = (b + (cream.b - b) * blend).round();
      }

      image.setPixelRgba(x, y, r, g, b, (alpha * 255).round());
    }
  }

  final math.Random random = math.Random(seed);
  for (int i = 0; i < 64; i++) {
    final double angle = random.nextDouble() * math.pi * 2;
    final double radius = 365 + random.nextDouble() * 300;
    final double sx = _cx + math.cos(angle) * radius;
    final double sy = _cy + math.sin(angle) * radius;
    if (sx < 8 || sy < 8 || sx > _size - 8 || sy > _size - 8) {
      continue;
    }
    final double dotRadius = 0.7 + random.nextDouble() * 2.3;
    final double alpha = 0.12 + random.nextDouble() * 0.24;
    final int bound = dotRadius.ceil() + 1;
    for (int dy = -bound; dy <= bound; dy++) {
      for (int dx = -bound; dx <= bound; dx++) {
        final double dist = math.sqrt(dx * dx + dy * dy);
        if (dist <= dotRadius) {
          final double soft =
              (1 - _clamp01((dist - (dotRadius - 1.2)) / 1.2)) * alpha;
          _blendPixel(image, sx.round() + dx, sy.round() + dy, cream.r, cream.g,
              cream.b, soft);
        }
      }
    }
  }
}

List<List<_Point>> _buildBlades(double cx, double cy, double rotationDegrees) {
  const double innerRadius = 112;
  const double outerRadius = 270;
  const int segments = 14;
  final double rotation = rotationDegrees * math.pi / 180;
  final List<List<_Point>> blades = <List<_Point>>[];

  for (int k = 0; k < 6; k++) {
    final double start = -math.pi / 2 + k * math.pi / 3 + rotation;
    final double outerSweep = 54 * math.pi / 180;
    final double innerSweep = 54 * math.pi / 180;
    final double shear = 6 * math.pi / 180;
    final List<_Point> points = <_Point>[];

    for (int i = 0; i <= segments; i++) {
      final double angle = start + outerSweep * (i / segments);
      points.add(_Point(cx + math.cos(angle) * outerRadius,
          cy + math.sin(angle) * outerRadius));
    }

    for (int i = 0; i <= segments; i++) {
      final double angle = start + shear + innerSweep * (1 - i / segments);
      points.add(_Point(cx + math.cos(angle) * innerRadius,
          cy + math.sin(angle) * innerRadius));
    }

    blades.add(points);
  }

  return blades;
}

bool _pointInPolygon(double x, double y, List<_Point> polygon) {
  bool inside = false;
  final int count = polygon.length;
  for (int i = 0, j = count - 1; i < count; j = i++) {
    final _Point a = polygon[i];
    final _Point b = polygon[j];
    final bool intersects = ((a.y > y) != (b.y > y)) &&
        (x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x);
    if (intersects) {
      inside = !inside;
    }
  }
  return inside;
}

void _paintSymbol(img.Image image, List<List<_Point>> blades) {
  const _Rgb cream = _Rgb(255, 245, 232);
  const _Rgb creamWarm = _Rgb(248, 223, 201);
  const _Rgb hole = _Rgb(13, 15, 21);
  const _Rgb limeLight = _Rgb(240, 255, 176);
  const _Rgb limeDeep = _Rgb(199, 233, 91);
  const List<_Rgb> coralLight = <_Rgb>[
    _Rgb(255, 150, 125),
    _Rgb(255, 122, 94),
    _Rgb(255, 170, 145),
  ];
  const List<_Rgb> coralDeep = <_Rgb>[
    _Rgb(214, 62, 36),
    _Rgb(233, 78, 49),
    _Rgb(197, 51, 28),
  ];

  const double ringRadius = 300;
  const double ringHalf = 14;
  const double thinOuter = 321;
  const double holeRadius = 112;
  const double dotRadius = 31;
  final int minX = (_cx - 330).floor();
  final int maxX = (_cx + 330).ceil();
  final int minY = (_cy - 330).floor();
  final int maxY = (_cy + 330).ceil();

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double dx = x - _cx;
      final double dy = y - _cy;
      final double radius = math.sqrt(dx * dx + dy * dy);
      if (radius > 330) {
        continue;
      }

      if (radius <= dotRadius) {
        final double t = _clamp01(radius / dotRadius);
        _Rgb dot = _lerpRgb(limeLight, limeDeep, t);
        final double hx = dx + 9;
        final double hy = dy + 10;
        if (hx * hx + hy * hy < 88) {
          dot = _lerpRgb(dot, _Rgb(255, 255, 238), 0.55);
        }
        _blendPixel(image, x, y, dot.r, dot.g, dot.b, 1);
        continue;
      }

      if (radius <= holeRadius) {
        _blendPixel(image, x, y, hole.r, hole.g, hole.b, 1);
        continue;
      }

      if (radius >= ringRadius - ringHalf && radius <= ringRadius + ringHalf) {
        final double light = _clamp01((-(dx + dy) / 620) + 0.5);
        final _Rgb ring = _lerpRgb(creamWarm, cream, light);
        _blendPixel(image, x, y, ring.r, ring.g, ring.b, 1);
        continue;
      }

      if ((radius - thinOuter).abs() <= 1.6) {
        _blendPixel(image, x, y, cream.r, cream.g, cream.b, 0.32);
        continue;
      }

      if (radius <= 270 && radius >= 112) {
        int bladeIndex = -1;
        for (int k = 0; k < blades.length; k++) {
          if (_pointInPolygon(x.toDouble(), y.toDouble(), blades[k])) {
            bladeIndex = k;
            break;
          }
        }
        if (bladeIndex >= 0) {
          final double shade = _clamp01(
            ((x - (_cx - 270)) / 540) * 0.6 + ((y - (_cy - 270)) / 540) * 0.4,
          );
          final _Rgb light = coralLight[bladeIndex % coralLight.length];
          final _Rgb deep = coralDeep[bladeIndex % coralDeep.length];
          _Rgb color = _lerpRgb(light, deep, shade);
          final double innerShade = _clamp01((radius - 112) / 158);
          color = _lerpRgb(_Rgb(120, 28, 17), color, 0.55 + innerShade * 0.45);
          _blendPixel(image, x, y, color.r, color.g, color.b, 1);
        }
      }
    }
  }
}
