// Generates the Fireworks Fun launcher icon.
//
// Usage: dart run tool/icon_gen.dart "<display name>" "<design style>"
//
// Writes:
//   assets/icon/app_icon.png             (1024x1024, opaque)
//   assets/icon/app_icon_foreground.png  (1024x1024, transparent, symbol in
//                                         the central 66% adaptive safe zone)
//
// The symbol is a original twelve-ray firework burst with a hot core, glowing
// tips, inner sparks and two cascading willow trails, drawn over a night-sky
// gradient. Geometry and palette are deterministic for a given name + style.

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

final img.Color _white = _rgba(255, 255, 255);
final img.Color _violet = _hex(0xB07CFF);
final img.Color _pink = _hex(0xFF5C9A);
final img.Color _gold = _hex(0xFFD23F);
final img.Color _cyan = _hex(0x3DD9E6);

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Fireworks Fun';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _seed('$displayName|$style');
  final int rotation = seed % 4;

  final img.Image icon = _paintBackground(seed);
  _paintBurst(
    icon,
    centerX: 512,
    centerY: 486,
    radius: 350,
    rotation: rotation,
    cascades: true,
    dust: true,
  );

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintBurst(
    foreground,
    centerX: 512,
    centerY: 512,
    radius: 282,
    rotation: rotation,
    cascades: true,
    dust: true,
  );

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);
  File('${outDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln(
    'Generated Fireworks Fun icon for "$displayName" ($style): '
    'rotation=$rotation seed=$seed',
  );
}

int _seed(String input) {
  int hash = 0x811C9DC5;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

img.Color _rgba(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

img.Color _hex(int value, [int a = 255]) => img.ColorRgba8(
      (value >> 16) & 0xFF,
      (value >> 8) & 0xFF,
      value & 0xFF,
      a,
    );

img.Color _withAlpha(img.Color color, double opacity) => img.ColorRgba8(
      color.r.toInt(),
      color.g.toInt(),
      color.b.toInt(),
      (255 * opacity).round().clamp(0, 255),
    );

img.Color _mix(img.Color a, img.Color b, double t) => img.ColorRgba8(
      (a.r + (b.r - a.r) * t).round(),
      (a.g + (b.g - a.g) * t).round(),
      (a.b + (b.b - a.b) * t).round(),
      (a.a + (b.a - a.a) * t).round(),
    );

double _cos(double angle) => math.cos(angle);
double _sin(double angle) => math.sin(angle);

img.Image _paintBackground(int seed) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  final img.Color top = _hex(0x070A22);
  final img.Color middle = _hex(0x15113F);
  final img.Color bottom = _hex(0x2E1558);
  for (int y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    final img.Color row = t < 0.6
        ? _mix(top, middle, t / 0.6)
        : _mix(middle, bottom, (t - 0.6) / 0.4);
    img.fillRect(image, x1: 0, y1: y, x2: _size - 1, y2: y, color: row);
  }

  // Cool halo behind the main burst.
  for (int r = 560; r >= 80; r -= 8) {
    img.fillCircle(
      image,
      x: 512,
      y: 486,
      radius: r,
      color: _rgba(120, 88, 255, 5),
      antialias: true,
    );
  }

  // Warm horizon glow rising from the bottom edge.
  for (int r = 460; r >= 80; r -= 10) {
    img.fillCircle(
      image,
      x: 512,
      y: 1130,
      radius: r,
      color: _rgba(255, 92, 154, 5),
      antialias: true,
    );
  }

  // Star field.
  final math.Random random = math.Random(seed + 17);
  for (int i = 0; i < 96; i++) {
    final int x = random.nextInt(_size);
    final int y = random.nextInt((_size * 0.88).round());
    final int radius = 1 + random.nextInt(3);
    final int alpha = 60 + random.nextInt(150);
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: radius,
      color: _rgba(255, 255, 255, alpha),
      antialias: true,
    );
  }
  for (int i = 0; i < 8; i++) {
    final int x = 70 + random.nextInt(_size - 140);
    final int y = 60 + random.nextInt((_size * 0.72).round());
    final double length = (9 + random.nextInt(8)).toDouble();
    _sparkle(
      image,
      x.toDouble(),
      y.toDouble(),
      length,
      _rgba(255, 255, 255, 170 + random.nextInt(50)),
    );
  }

  return image;
}

void _paintBurst(
  img.Image image, {
  required int centerX,
  required int centerY,
  required double radius,
  required int rotation,
  required bool cascades,
  required bool dust,
}) {
  final double cx = centerX.toDouble();
  final double cy = centerY.toDouble();
  final double r = radius;
  final List<img.Color> palette = <img.Color>[_pink, _gold, _cyan, _violet];
  const int rayCount = 12;
  final double startAngle = 0.26 + rotation * math.pi / 26;

  // Soft warm aura around the burst.
  for (int i = 12; i >= 1; i--) {
    img.fillCircle(
      image,
      x: centerX,
      y: centerY,
      radius: (r * 0.42 * i / 12).round().clamp(8, _size),
      color: _rgba(255, 150, 210, 5),
      antialias: true,
    );
  }

  // Two willow trails falling from the burst.
  if (cascades) {
    for (final int side in <int>[-1, 1]) {
      final img.Color base =
          side < 0 ? _mix(_violet, _white, 0.2) : _mix(_cyan, _white, 0.2);
      const int steps = 22;
      for (int i = 0; i <= steps; i++) {
        final double t = i / steps;
        final double x = cx + side * r * (0.2 + 0.46 * t);
        final double y =
            cy + r * (0.24 + 0.62 * t + 0.06 * _sin(math.pi * t));
        final double fade = 1 - 0.78 * t;
        final int dotRadius =
            (r * 0.052 * (1 - 0.58 * t)).round().clamp(4, 32);
        img.fillCircle(
          image,
          x: x.round(),
          y: y.round(),
          radius: dotRadius + (r * 0.025).round(),
          color: _withAlpha(base, 0.12 * fade),
          antialias: true,
        );
        img.fillCircle(
          image,
          x: x.round(),
          y: y.round(),
          radius: dotRadius,
          color: _withAlpha(_mix(base, _white, 0.32 + 0.3 * t), fade),
          antialias: true,
        );
      }
    }
  }

  // Inner spark ring, sitting between the rays.
  for (int i = 0; i < rayCount; i++) {
    final double angle = startAngle + (i + 0.5) * (math.pi * 2 / rayCount);
    final double x = cx + _cos(angle) * r * 0.36;
    final double y = cy + _sin(angle) * r * 0.36;
    final img.Color color =
        _mix(palette[(i ~/ 2 + rotation) % palette.length], _white, 0.55);
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: (r * 0.02).round().clamp(3, 12),
      color: _withAlpha(color, 0.95),
      antialias: true,
    );
  }

  // Main rays with tapered segments, glow and glowing tips.
  for (int i = 0; i < rayCount; i++) {
    final bool long = i.isEven;
    final double angle = startAngle + i * (math.pi * 2 / rayCount);
    final double r0 = r * 0.2;
    final double r1 = r * (long ? 0.7 : 0.56);
    final double rMiddle = r0 + (r1 - r0) * 0.46;
    final img.Color base =
        palette[(i ~/ 2 + rotation) % palette.length];
    final img.Color light = _mix(base, _white, 0.62);

    img.drawLine(
      image,
      x1: (cx + _cos(angle) * r0).round(),
      y1: (cy + _sin(angle) * r0).round(),
      x2: (cx + _cos(angle) * r1).round(),
      y2: (cy + _sin(angle) * r1).round(),
      color: _withAlpha(base, 0.2),
      thickness: (r * 0.15).round(),
      antialias: true,
    );
    img.drawLine(
      image,
      x1: (cx + _cos(angle) * r0).round(),
      y1: (cy + _sin(angle) * r0).round(),
      x2: (cx + _cos(angle) * rMiddle).round(),
      y2: (cy + _sin(angle) * rMiddle).round(),
      color: light,
      thickness: (r * 0.06).round(),
      antialias: true,
    );
    img.drawLine(
      image,
      x1: (cx + _cos(angle) * rMiddle).round(),
      y1: (cy + _sin(angle) * rMiddle).round(),
      x2: (cx + _cos(angle) * r1).round(),
      y2: (cy + _sin(angle) * r1).round(),
      color: base,
      thickness: (r * 0.042).round(),
      antialias: true,
    );

    final double tipRadius = r * (long ? 0.056 : 0.038);
    final double tipDistance = r1 + tipRadius * 0.55;
    final double tipX = cx + _cos(angle) * tipDistance;
    final double tipY = cy + _sin(angle) * tipDistance;
    img.fillCircle(
      image,
      x: tipX.round(),
      y: tipY.round(),
      radius: (tipRadius * 2.1).round(),
      color: _withAlpha(base, 0.22),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: tipX.round(),
      y: tipY.round(),
      radius: tipRadius.round(),
      color: _mix(base, _white, 0.12 + 0.3 * (long ? 1 : 0)),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: (tipX - tipRadius * 0.28).round(),
      y: (tipY - tipRadius * 0.3).round(),
      radius: (tipRadius * 0.36).round().clamp(2, 20),
      color: _withAlpha(_white, 0.92),
      antialias: true,
    );
  }

  // Hot core: layered glow, golden disc, white centre.
  for (int i = 10; i >= 1; i--) {
    img.fillCircle(
      image,
      x: centerX,
      y: centerY,
      radius: (r * 0.135 * i / 10).round() + 8,
      color: _rgba(255, 208, 120, 14),
      antialias: true,
    );
  }
  img.fillCircle(
    image,
    x: centerX,
    y: centerY,
    radius: (r * 0.092).round(),
    color: _hex(0xFFE7A6),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: centerX,
    y: centerY,
    radius: (r * 0.06).round(),
    color: _white,
    antialias: true,
  );

  // Floating sparkles around the burst.
  if (dust) {
    const List<List<double>> specks = <List<double>>[
      <double>[-0.86, -0.28, 0.05],
      <double>[0.84, -0.4, 0.044],
      <double>[-0.66, 0.44, 0.036],
      <double>[0.74, 0.5, 0.04],
      <double>[0.06, -0.88, 0.048],
      <double>[-0.4, -0.76, 0.032],
      <double>[0.4, 0.82, 0.034],
    ];
    for (int i = 0; i < specks.length; i++) {
      final double x = cx + specks[i][0] * r;
      final double y = cy + specks[i][1] * r;
      final double length = specks[i][2] * r;
      final img.Color color = _withAlpha(
        _mix(palette[i % palette.length], _white, 0.6),
        0.9,
      );
      _sparkle(image, x, y, length, color);
    }
  }
}

void _sparkle(
  img.Image image,
  double x,
  double y,
  double length,
  img.Color color,
) {
  final int thickness = math.max(3, (length * 0.2).round());
  final int xi = x.round();
  final int yi = y.round();
  img.drawLine(
    image,
    x1: xi,
    y1: (y - length).round(),
    x2: xi,
    y2: (y + length).round(),
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: (x - length).round(),
    y1: yi,
    x2: (x + length).round(),
    y2: yi,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: xi,
    y: yi,
    radius: math.max(3, (length * 0.3).round()),
    color: color,
    antialias: true,
  );
}
