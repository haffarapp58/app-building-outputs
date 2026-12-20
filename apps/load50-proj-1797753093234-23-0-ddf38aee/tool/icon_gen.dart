import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display name> <style>');
    exit(64);
  }

  final String displayName = args[0];
  final String style = args[1];
  final int seed = _seedOf('$displayName|$style');

  final img.ColorRgba8 accent = _pickAccent(seed);
  final img.ColorRgba8 top = img.ColorRgba8(9 + seed % 5, 58 + seed % 7, 43, 255);
  final img.ColorRgba8 bottom = img.ColorRgba8(29, 120 + seed % 9, 86, 255);

  final img.Image background = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintBackground(background, top: top, bottom: bottom, seed: seed, accent: accent);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));

  _paintSymbol(background, accent: accent);
  _paintSymbol(foreground, accent: accent);

  final Directory outDir = Directory('assets/icon')..createSync(recursive: true);
  File('${outDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background, level: 6));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln(
    'Generated checklist icon for "$displayName" (style: $style) at ${outDir.path}',
  );
}

int _seedOf(String value) {
  var hash = 17;
  for (final int unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgba8 _pickAccent(int seed) {
  final List<img.ColorRgba8> accents = <img.ColorRgba8>[
    img.ColorRgba8(244, 183, 64, 255),
    img.ColorRgba8(255, 159, 110, 255),
    img.ColorRgba8(154, 216, 108, 255),
  ];
  return accents[seed % accents.length];
}

img.ColorRgba8 _lerp(
  img.ColorRgba8 a,
  img.ColorRgba8 b,
  double t,
) {
  return img.ColorRgba8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
    (a.a + (b.a - a.a) * t).round(),
  );
}

void _paintBackground(
  img.Image canvas, {
  required img.ColorRgba8 top,
  required img.ColorRgba8 bottom,
  required int seed,
  required img.ColorRgba8 accent,
}) {
  for (int y = 0; y < _size; y++) {
    final double raw = y / (_size - 1);
    final double t = raw * raw * (3 - 2 * raw);
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _lerp(top, bottom, t),
      alphaBlend: false,
    );
  }

  final int cx1 = 818 - (seed % 5) * 14;
  final int cy1 = 142 + (seed % 3) * 20;
  img.fillCircle(
    canvas,
    x: cx1,
    y: cy1,
    radius: 250 + (seed % 4) * 16,
    color: img.ColorRgba8(255, 255, 255, 16),
    antialias: true,
  );

  img.fillCircle(
    canvas,
    x: 152,
    y: 928,
    radius: 230 + (seed % 3) * 18,
    color: img.ColorRgba8(5, 34, 24, 34),
    antialias: true,
  );

  img.fillCircle(
    canvas,
    x: 128,
    y: 176,
    radius: 46 + (seed % 4) * 6,
    color: img.ColorRgba8(accent.r.toInt(), accent.g.toInt(), accent.b.toInt(), 46),
    antialias: true,
  );
}

void _paintSymbol(img.Image canvas, {required img.ColorRgba8 accent}) {
  final img.ColorRgba8 cardColor = img.ColorRgba8(247, 251, 247, 255);
  final img.ColorRgba8 green = img.ColorRgba8(31, 122, 92, 255);
  final img.ColorRgba8 lineColor = img.ColorRgba8(194, 214, 202, 255);
  final img.ColorRgba8 ringColor = img.ColorRgba8(158, 185, 168, 255);
  final img.ColorRgba8 holeColor = img.ColorRgba8(18, 72, 55, 255);

  // Soft drop shadow.
  img.fillRect(
    canvas,
    x1: 292,
    y1: 250,
    x2: 762,
    y2: 812,
    radius: 92,
    color: img.ColorRgba8(4, 26, 18, 80),
  );

  // Clipboard body.
  img.fillRect(
    canvas,
    x1: 278,
    y1: 232,
    x2: 746,
    y2: 790,
    radius: 86,
    color: cardColor,
  );

  // Clipboard clip.
  img.fillRect(
    canvas,
    x1: 398,
    y1: 188,
    x2: 626,
    y2: 272,
    radius: 42,
    color: accent,
  );
  img.fillRect(
    canvas,
    x1: 474,
    y1: 204,
    x2: 550,
    y2: 236,
    radius: 16,
    color: holeColor,
  );

  // First checklist row: large completed item.
  _paintCheckCircle(canvas, cx: 376, cy: 384, radius: 44, color: green);
  _paintCheck(
    canvas,
    cx: 376,
    cy: 384,
    radius: 44,
    thickness: 15,
    color: cardColor,
  );
  img.fillRect(
    canvas,
    x1: 444,
    y1: 371,
    x2: 686,
    y2: 401,
    radius: 15,
    color: lineColor,
  );

  // Second checklist row: completed item.
  _paintCheckCircle(canvas, cx: 376, cy: 528, radius: 32, color: green);
  _paintCheck(
    canvas,
    cx: 376,
    cy: 528,
    radius: 32,
    thickness: 11,
    color: cardColor,
  );
  img.fillRect(
    canvas,
    x1: 430,
    y1: 517,
    x2: 648,
    y2: 541,
    radius: 12,
    color: lineColor,
  );

  // Third checklist row: still open.
  img.fillCircle(
    canvas,
    x: 376,
    y: 672,
    radius: 32,
    color: ringColor,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 376,
    y: 672,
    radius: 23,
    color: cardColor,
    antialias: true,
  );
  img.fillRect(
    canvas,
    x1: 430,
    y1: 661,
    x2: 598,
    y2: 685,
    radius: 12,
    color: lineColor,
  );

  // Small accent tick marks on the left edge of the clip.
  img.fillRect(
    canvas,
    x1: 420,
    y1: 216,
    x2: 452,
    y2: 232,
    radius: 8,
    color: img.ColorRgba8(255, 255, 255, 150),
  );
}

void _paintCheckCircle(
  img.Image canvas, {
  required int cx,
  required int cy,
  required int radius,
  required img.ColorRgba8 color,
}) {
  img.fillCircle(
    canvas,
    x: cx,
    y: cy,
    radius: radius,
    color: color,
    antialias: true,
  );
}

void _paintCheck(
  img.Image canvas, {
  required int cx,
  required int cy,
  required int radius,
  required int thickness,
  required img.ColorRgba8 color,
}) {
  final int x1 = (cx - radius * 0.45).round();
  final int y1 = (cy + radius * 0.03).round();
  final int x2 = (cx - radius * 0.12).round();
  final int y2 = (cy + radius * 0.34).round();
  final int x3 = (cx + radius * 0.48).round();
  final int y3 = (cy - radius * 0.34).round();

  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: color,
    thickness: thickness,
    antialias: true,
  );

  final int cap = (thickness / 2).round();
  for (final List<int> point in <List<int>>[
    <int>[x1, y1],
    <int>[x2, y2],
    <int>[x3, y3],
  ]) {
    img.fillCircle(
      canvas,
      x: point[0],
      y: point[1],
      radius: cap,
      color: color,
      antialias: true,
    );
  }
}
