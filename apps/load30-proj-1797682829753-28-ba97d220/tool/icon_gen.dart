import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

// Material 3 teal tonal palette with a warm accent.
final img.Color _bg = img.ColorRgb8(0, 105, 92);
final img.Color _bgLight = img.ColorRgb8(16, 133, 116);
final img.Color _bgDark = img.ColorRgb8(0, 82, 71);
final img.Color _tealDeep = img.ColorRgb8(0, 107, 91);
final img.Color _tealSoft = img.ColorRgb8(127, 196, 184);
final img.Color _tealPale = img.ColorRgb8(155, 211, 200);
final img.Color _cream = img.ColorRgb8(255, 248, 231);
final img.Color _shadow = img.ColorRgba8(0, 20, 16, 56);

final List<img.Color> _accents = <img.Color>[
  img.ColorRgb8(255, 202, 40),
  img.ColorRgb8(255, 171, 145),
  img.ColorRgb8(255, 224, 130),
];

int _stableHash(String value) {
  var hash = 0x811c9dc5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

void _paintBackground(img.Image canvas) {
  img.fill(canvas, color: _bg);
  img.fillCircle(
    canvas,
    x: 864,
    y: 136,
    radius: 430,
    color: _bgLight,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 96,
    y: 944,
    radius: 440,
    color: _bgDark,
    antialias: true,
  );
}

void _drawStroke(
  img.Image canvas, {
  required List<List<int>> points,
  required int radius,
  required img.Color color,
}) {
  for (int index = 0; index < points.length - 1; index++) {
    final int x1 = points[index][0];
    final int y1 = points[index][1];
    final int x2 = points[index + 1][0];
    final int y2 = points[index + 1][1];
    final int steps = math.sqrt(
      math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2),
    ).ceil();
    for (int step = 0; step <= steps; step++) {
      final double t = steps == 0 ? 0 : step / steps;
      img.fillCircle(
        canvas,
        x: (x1 + (x2 - x1) * t).round(),
        y: (y1 + (y2 - y1) * t).round(),
        radius: radius,
        color: color,
        antialias: true,
      );
    }
  }
}

void _drawChecklist(
  img.Image canvas, {
  required img.Color accent,
  required bool withShadow,
}) {
  // Rounded checklist card.
  const int left = 252;
  const int right = 772;
  const int top = 204;
  const int bottom = 824;

  if (withShadow) {
    img.fillRect(
      canvas,
      x1: left,
      y1: top + 26,
      x2: right,
      y2: bottom + 26,
      radius: 124,
      color: _shadow,
    );
  }
  img.fillRect(
    canvas,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: 120,
    color: _cream,
  );

  // Clipboard clip at the top.
  img.fillRect(
    canvas,
    x1: 420,
    y1: 180,
    x2: 604,
    y2: 246,
    radius: 30,
    color: accent,
  );

  // Row 1: completed item with a bold check mark.
  const int rowOneY = 392;
  img.fillCircle(
    canvas,
    x: 392,
    y: rowOneY,
    radius: 70,
    color: _tealDeep,
    antialias: true,
  );
  _drawStroke(
    canvas,
    points: <List<int>>[
      <int>[358, rowOneY + 2],
      <int>[383, rowOneY + 28],
      <int>[430, rowOneY - 30],
    ],
    radius: 14,
    color: _cream,
  );
  img.fillRect(
    canvas,
    x1: 488,
    y1: rowOneY - 22,
    x2: 692,
    y2: rowOneY + 22,
    radius: 22,
    color: _tealDeep,
  );

  // Row 2: empty ring and a slightly shorter line.
  const int rowTwoY = 548;
  img.fillCircle(
    canvas,
    x: 392,
    y: rowTwoY,
    radius: 46,
    color: _tealSoft,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 392,
    y: rowTwoY,
    radius: 27,
    color: _cream,
    antialias: true,
  );
  img.fillRect(
    canvas,
    x1: 470,
    y1: rowTwoY - 22,
    x2: 692,
    y2: rowTwoY + 22,
    radius: 22,
    color: _tealPale,
  );

  // Row 3: empty ring and the shortest line.
  const int rowThreeY = 694;
  img.fillCircle(
    canvas,
    x: 392,
    y: rowThreeY,
    radius: 46,
    color: _tealSoft,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 392,
    y: rowThreeY,
    radius: 27,
    color: _cream,
    antialias: true,
  );
  img.fillRect(
    canvas,
    x1: 470,
    y1: rowThreeY - 22,
    x2: 650,
    y2: rowThreeY + 22,
    radius: 22,
    color: _tealPale,
  );

  // Small expressive accents kept inside the adaptive safe zone.
  img.fillCircle(
    canvas,
    x: 228,
    y: 330,
    radius: 18,
    color: accent,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 806,
    y: 704,
    radius: 24,
    color: accent,
    antialias: true,
  );
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int hash = _stableHash('$name|$style');
  final img.Color accent = _accents[hash % _accents.length];

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);

  final img.Image icon = img.Image(width: _size, height: _size);
  _paintBackground(icon);
  _drawChecklist(icon, accent: accent, withShadow: true);
  File('${outDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon));

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawChecklist(foreground, accent: accent, withShadow: false);
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icons for "$name" ($style) in ${outDir.path}',
  );
}
