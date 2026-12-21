import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 76';
  final style = args.length > 1 ? args[1] : 'modern';

  var hash = 17;
  for (final rune in '$name|$style'.runes) {
    hash = (hash * 31 + rune) & 0x7fffffff;
  }

  final accents = <List<int>>[
    [139, 232, 203],
    [255, 213, 138],
    [205, 185, 255],
    [155, 215, 255],
  ];
  final accent = accents[hash % accents.length];
  final shift = ((hash >> 4) % 11) - 5;

  final top = <int>[10, 58, 53];
  final bottom = <int>[25 + shift, 110 + shift, 95 + shift];
  final inner = <int>[15 + shift, 76 + shift, 68 + shift];
  final ring = <int>[245, 251, 248];
  final check = <int>[245, 251, 248];

  final background = img.Image(width: _size, height: _size);
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final color = img.ColorRgb8(
      _lerp(top[0], bottom[0], t),
      _lerp(top[1], bottom[1], t),
      _lerp(top[2], bottom[2], t),
    );
    img.drawLine(
      background,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: color,
    );
  }

  img.fillCircle(
    background,
    x: 910,
    y: 130,
    radius: 330,
    color: img.ColorRgb8(16 + shift, 78 + shift, 70 + shift),
    antialias: true,
  );
  img.fillCircle(
    background,
    x: 110,
    y: 970,
    radius: 310,
    color: img.ColorRgb8(12 + shift, 62 + shift, 56 + shift),
    antialias: true,
  );

  _drawSymbol(
    background,
    ring: img.ColorRgb8(ring[0], ring[1], ring[2]),
    inner: img.ColorRgb8(inner[0], inner[1], inner[2]),
    check: img.ColorRgb8(check[0], check[1], check[2]),
    dot: img.ColorRgb8(accent[0], accent[1], accent[2]),
  );

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(
    foreground,
    ring: img.ColorRgba8(ring[0], ring[1], ring[2], 255),
    inner: img.ColorRgba8(inner[0], inner[1], inner[2], 255),
    check: img.ColorRgba8(check[0], check[1], check[2], 255),
    dot: img.ColorRgba8(accent[0], accent[1], accent[2], 255),
  );

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Generated launcher icons in ${directory.path}');
}

int _lerp(int a, int b, double t) => (a + (b - a) * t).round();

void _drawSymbol(
  img.Image image, {
  required img.Color ring,
  required img.Color inner,
  required img.Color check,
  required img.Color dot,
}) {
  const cx = 512;
  const cy = 452;

  img.fillCircle(image, x: cx, y: cy, radius: 280, color: ring, antialias: true);
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: 222,
    color: inner,
    antialias: true,
  );

  _drawCapsule(
    image,
    x1: 392,
    y1: 458,
    x2: 480,
    y2: 548,
    radius: 37,
    color: check,
  );
  _drawCapsule(
    image,
    x1: 480,
    y1: 548,
    x2: 650,
    y2: 372,
    radius: 37,
    color: check,
  );

  for (final x in const [418, 512, 606]) {
    img.fillCircle(
      image,
      x: x,
      y: 802,
      radius: 24,
      color: dot,
      antialias: true,
    );
  }
}

void _drawCapsule(
  img.Image image, {
  required double x1,
  required double y1,
  required double x2,
  required double y2,
  required double radius,
  required img.Color color,
}) {
  const samples = 4;
  final dx = x2 - x1;
  final dy = y2 - y1;
  final lengthSquared = dx * dx + dy * dy;
  final radiusSquared = radius * radius;
  final minX = math.max(0, (math.min(x1, x2) - radius - 1).floor());
  final maxX =
      math.min(image.width - 1, (math.max(x1, x2) + radius + 1).ceil());
  final minY = math.max(0, (math.min(y1, y2) - radius - 1).floor());
  final maxY =
      math.min(image.height - 1, (math.max(y1, y2) + radius + 1).ceil());

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      var covered = 0;
      for (var sy = 0; sy < samples; sy++) {
        for (var sx = 0; sx < samples; sx++) {
          final px = x + (sx + 0.5) / samples - 0.5;
          final py = y + (sy + 0.5) / samples - 0.5;
          var t = lengthSquared == 0
              ? 0.0
              : ((px - x1) * dx + (py - y1) * dy) / lengthSquared;
          t = t.clamp(0.0, 1.0);
          final cx = x1 + t * dx;
          final cy = y1 + t * dy;
          final ex = px - cx;
          final ey = py - cy;
          if (ex * ex + ey * ey <= radiusSquared) {
            covered++;
          }
        }
      }
      if (covered > 0) {
        img.drawPixel(
          image,
          x,
          y,
          color,
          alpha: covered / (samples * samples),
        );
      }
    }
  }
}
