import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 14-0';
  final String style = args.length > 1 ? args[1] : 'modern';

  final _Palette palette = _paletteFor(name, style);

  final img.Image full = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  for (int y = 0; y < _size; y += 1) {
    for (int x = 0; x < _size; x += 1) {
      final List<double> background = _backgroundAt(x, y, palette);
      final _Sample sample = _symbolAt(x, y, 1.0);
      final List<double> blended = _composite(background, sample, palette);
      full.setPixelRgba(
        x,
        y,
        blended[0].round(),
        blended[1].round(),
        blended[2].round(),
        255,
      );

      final _Sample fg = _symbolAt(x, y, 0.98);
      final List<double> fgColor = _composite(
        <double>[0, 0, 0, 0],
        fg,
        palette,
      );
      final double fgAlpha = fgColor[3];
      if (fgAlpha <= 0) {
        foreground.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        final double invAlpha = 255 / fgAlpha;
        foreground.setPixelRgba(
          x,
          y,
          (fgColor[0] * invAlpha).clamp(0.0, 255.0).round(),
          (fgColor[1] * invAlpha).clamp(0.0, 255.0).round(),
          (fgColor[2] * invAlpha).clamp(0.0, 255.0).round(),
          fgAlpha.round(),
        );
      }
    }
  }

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);
  File('${outDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(full));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

class _Palette {
  const _Palette({
    required this.bgA,
    required this.bgB,
    required this.glow,
    required this.cream,
    required this.accent,
  });

  final List<int> bgA;
  final List<int> bgB;
  final List<int> glow;
  final List<int> cream;
  final List<int> accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgA: <int>[10, 53, 44],
    bgB: <int>[27, 117, 98],
    glow: <int>[63, 165, 139],
    cream: <int>[243, 251, 247],
    accent: <int>[255, 200, 87],
  ),
  _Palette(
    bgA: <int>[12, 47, 63],
    bgB: <int>[29, 107, 124],
    glow: <int>[71, 166, 181],
    cream: <int>[240, 251, 252],
    accent: <int>[255, 182, 94],
  ),
  _Palette(
    bgA: <int>[18, 51, 38],
    bgB: <int>[42, 122, 85],
    glow: <int>[90, 179, 134],
    cream: <int>[245, 252, 245],
    accent: <int>[255, 209, 102],
  ),
];

_Palette _paletteFor(String name, String style) {
  final int hash = _fnvHash('$name|$style');
  return _palettes[hash % _palettes.length];
}

int _fnvHash(String value) {
  var hash = 2166136261;
  for (final int code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

// Symbol geometry, in symbol units centered on the image.
const double _ringRadius = 244;
const double _ringHalfWidth = 15;
const double _checkHalfWidth = 29;
const double _smallDotRadius = 19;
const double _topDotRadius = 38;
const double _dotOrbit = 244;

const List<List<double>> _checkPoints = <List<double>>[
  <double>[-104, 6],
  <double>[-28, 84],
  <double>[118, -76],
];

const List<double> _smallDotAngles = <double>[0, 1.5707963267948966, 3.141592653589793];
const double _topAngle = -1.5707963267948966;

class _Sample {
  const _Sample({
    required this.creamCoverage,
    required this.accentCoverage,
  });

  final double creamCoverage;
  final double accentCoverage;
}

_Sample _symbolAt(int px, int py, double scale) {
  const double cx = _size / 2;
  const double cy = _size / 2;
  final double dx = (px + 0.5 - cx) / scale;
  final double dy = (py + 0.5 - cy) / scale;
  final double distance = math.sqrt(dx * dx + dy * dy);

  // Three small orbit dots and one larger accent dot at the top.
  var cream = _smoothCoverage(
    (distance - _ringRadius).abs() - _ringHalfWidth,
  );

  for (final double angle in _smallDotAngles) {
    final double ox = math.cos(angle) * _dotOrbit;
    final double oy = math.sin(angle) * _dotOrbit;
    final double dotDistance =
        math.sqrt((dx - ox) * (dx - ox) + (dy - oy) * (dy - oy));
    cream = math.max(
      cream,
      _smoothCoverage(dotDistance - _smallDotRadius),
    );
  }

  // Rounded-stroke checkmark in the center.
  final double seg1 = _segmentDistance(
    dx,
    dy,
    _checkPoints[0][0],
    _checkPoints[0][1],
    _checkPoints[1][0],
    _checkPoints[1][1],
  );
  final double seg2 = _segmentDistance(
    dx,
    dy,
    _checkPoints[1][0],
    _checkPoints[1][1],
    _checkPoints[2][0],
    _checkPoints[2][1],
  );
  final double checkDistance = math.min(seg1, seg2);
  cream = math.max(
    cream,
    _smoothCoverage(checkDistance - _checkHalfWidth),
  );

  final double topX = math.cos(_topAngle) * _dotOrbit;
  final double topY = math.sin(_topAngle) * _dotOrbit;
  final double topDistance =
      math.sqrt((dx - topX) * (dx - topX) + (dy - topY) * (dy - topY));
  final double accent = _smoothCoverage(topDistance - _topDotRadius);

  return _Sample(creamCoverage: cream, accentCoverage: accent);
}

double _smoothCoverage(double signedDistance) {
  const double aa = 1.35;
  return (0.5 - signedDistance / aa).clamp(0.0, 1.0).toDouble();
}

double _segmentDistance(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final double vx = bx - ax;
  final double vy = by - ay;
  final double wx = px - ax;
  final double wy = py - ay;
  final double lengthSquared = vx * vx + vy * vy;
  final double t =
      ((wx * vx + wy * vy) / lengthSquared).clamp(0.0, 1.0).toDouble();
  final double qx = ax + vx * t;
  final double qy = ay + vy * t;
  final double ex = px - qx;
  final double ey = py - qy;
  return math.sqrt(ex * ex + ey * ey);
}

List<double> _backgroundAt(int x, int y, _Palette palette) {
  final double u = x / (_size - 1);
  final double v = y / (_size - 1);
  final double t = (u * 0.32 + v * 0.68).clamp(0.0, 1.0);

  double r = _lerp(palette.bgA[0].toDouble(), palette.bgB[0].toDouble(), t);
  double g = _lerp(palette.bgA[1].toDouble(), palette.bgB[1].toDouble(), t);
  double b = _lerp(palette.bgA[2].toDouble(), palette.bgB[2].toDouble(), t);

  final double gx = u - 0.28;
  final double gy = v - 0.22;
  final double glowDistance = math.sqrt(gx * gx + gy * gy) / 0.62;
  if (glowDistance < 1) {
    final double glow = math.pow(1 - glowDistance, 2).toDouble() * 0.52;
    r = _lerp(r, palette.glow[0].toDouble(), glow);
    g = _lerp(g, palette.glow[1].toDouble(), glow);
    b = _lerp(b, palette.glow[2].toDouble(), glow);
  }

  // Gentle vignette keeps the central symbol crisp and readable.
  final double cx = u - 0.5;
  final double cy = v - 0.5;
  final double corner = math.sqrt(cx * cx + cy * cy) / 0.7071;
  final double vignette = 1 - 0.20 * corner * corner;
  r *= vignette;
  g *= vignette;
  b *= vignette;

  // Faint concentric orbit line for depth.
  final double dx = (x + 0.5 - _size / 2) / 1.0;
  final double dy = (y + 0.5 - _size / 2) / 1.0;
  final double orbitDistance = math.sqrt(dx * dx + dy * dy);
  final double faintRing =
      1 - ((orbitDistance - 392).abs() / 1.6).clamp(0.0, 1.0);
  if (faintRing > 0) {
    final double amount = faintRing * 0.055;
    r = _lerp(r, palette.cream[0].toDouble(), amount);
    g = _lerp(g, palette.cream[1].toDouble(), amount);
    b = _lerp(b, palette.cream[2].toDouble(), amount);
  }

  return <double>[
    r.clamp(0.0, 255.0).toDouble(),
    g.clamp(0.0, 255.0).toDouble(),
    b.clamp(0.0, 255.0).toDouble(),
    255,
  ];
}

List<double> _composite(
  List<double> base,
  _Sample sample,
  _Palette palette,
) {
  // Premultiplied RGBA in the 0..255 range.
  var r = base[0];
  var g = base[1];
  var b = base[2];
  var a = base[3];

  final double creamAlpha = sample.creamCoverage.clamp(0.0, 1.0).toDouble();
  if (creamAlpha > 0) {
    final double inv = 1 - creamAlpha;
    r = palette.cream[0] * creamAlpha + r * inv;
    g = palette.cream[1] * creamAlpha + g * inv;
    b = palette.cream[2] * creamAlpha + b * inv;
    a = 255 * creamAlpha + a * inv;
  }

  final double accentAlpha = sample.accentCoverage.clamp(0.0, 1.0).toDouble();
  if (accentAlpha > 0) {
    final double inv = 1 - accentAlpha;
    r = palette.accent[0] * accentAlpha + r * inv;
    g = palette.accent[1] * accentAlpha + g * inv;
    b = palette.accent[2] * accentAlpha + b * inv;
    a = 255 * accentAlpha + a * inv;
  }

  return <double>[r, g, b, a];
}

double _lerp(double a, double b, double t) => a + (b - a) * t;
