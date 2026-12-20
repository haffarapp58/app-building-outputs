import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvas = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 10-0';
  final String style = args.length > 1 ? args[1] : 'Modern (Material 3)';

  final Directory outDir = Directory('assets/icon')..createSync(recursive: true);

  final img.Image opaque = _renderIcon(
    name: name,
    style: style,
    transparent: false,
  );
  final img.Image foreground = _renderIcon(
    name: name,
    style: style,
    transparent: true,
  );

  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated 1024x1024 checklist icons for "$name" ($style).',
  );
}

img.Image _renderIcon({
  required String name,
  required String style,
  required bool transparent,
}) {
  final img.Image image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );

  if (transparent) {
    img.fill(image, color: _rgba(0, 0, 0, 0));
  } else {
    final int hash = _stableHash('$name|$style');
    _paintBackground(image, deep: hash.isEven);
  }

  final img.Color cardColor = transparent
      ? _rgb(31, 90, 63)
      : _rgb(244, 250, 245);
  final img.Color inkColor = transparent
      ? _rgb(244, 250, 245)
      : _rgb(36, 86, 63);
  final img.Color doneLineColor = transparent
      ? _rgb(244, 250, 245)
      : _rgb(47, 107, 79);
  final img.Color pendingLineColor = transparent
      ? _rgb(150, 190, 168)
      : _rgb(199, 221, 208);
  final img.Color pendingRingColor = transparent
      ? _rgb(244, 250, 245)
      : _rgb(120, 157, 136);
  final img.Color accent = _rgb(255, 180, 162);

  img.fillRect(
    image,
    x1: 224,
    y1: 224,
    x2: 800,
    y2: 800,
    color: cardColor,
    radius: 132,
  );

  const List<int> rowCenters = <int>[356, 512, 668];

  for (int index = 0; index < rowCenters.length; index++) {
    final bool done = index < 2;
    final int cy = rowCenters[index];

    if (done) {
      img.fillCircle(
        image,
        x: 364,
        y: cy,
        radius: 48,
        color: inkColor,
        antialias: true,
      );
      _drawCheck(
        image,
        cx: 364,
        cy: cy,
        size: 52,
        color: cardColor,
        thickness: 15,
      );
      _thickLine(
        image,
        x1: 448,
        y1: cy,
        x2: 708,
        y2: cy,
        color: doneLineColor,
        thickness: 32,
      );
    } else {
      img.fillCircle(
        image,
        x: 364,
        y: cy,
        radius: 48,
        color: pendingRingColor,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: 364,
        y: cy,
        radius: 32,
        color: cardColor,
        antialias: true,
      );
      _thickLine(
        image,
        x1: 448,
        y1: cy,
        x2: 708,
        y2: cy,
        color: pendingLineColor,
        thickness: 32,
      );
    }
  }

  img.fillCircle(
    image,
    x: 786,
    y: 786,
    radius: 42,
    color: accent,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 773,
    y: 773,
    radius: 12,
    color: _rgba(255, 255, 255, 120),
    antialias: true,
  );

  return image;
}

void _paintBackground(img.Image image, {required bool deep}) {
  final img.Color top = deep ? _rgb(17, 48, 36) : _rgb(24, 64, 47);
  final img.Color bottom = deep ? _rgb(38, 92, 68) : _rgb(52, 116, 86);

  for (int y = 0; y < image.height; y++) {
    final double t = y / (image.height - 1);
    final int r = (top.r + (bottom.r - top.r) * t).round().clamp(0, 255);
    final int g = (top.g + (bottom.g - top.g) * t).round().clamp(0, 255);
    final int b = (top.b + (bottom.b - top.b) * t).round().clamp(0, 255);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  img.fillCircle(
    image,
    x: 128,
    y: 118,
    radius: 120,
    color: _rgba(255, 255, 255, 14),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 902,
    y: 902,
    radius: 160,
    color: _rgba(255, 255, 255, 10),
    antialias: true,
  );
}

void _drawCheck(
  img.Image image, {
  required int cx,
  required int cy,
  required int size,
  required img.Color color,
  required int thickness,
}) {
  final int x1 = cx - (size * 0.46).round();
  final int y1 = cy + (size * 0.02).round();
  final int x2 = cx - (size * 0.10).round();
  final int y2 = cy + (size * 0.36).round();
  final int x3 = cx + (size * 0.50).round();
  final int y3 = cy - (size * 0.34).round();

  _thickLine(image, x1: x1, y1: y1, x2: x2, y2: y2, color: color, thickness: thickness);
  _thickLine(image, x1: x2, y1: y2, x2: x3, y2: y3, color: color, thickness: thickness);
}

void _thickLine(
  img.Image image, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required img.Color color,
  required int thickness,
}) {
  final int dx = x2 - x1;
  final int dy = y2 - y1;
  final int span = dx.abs() > dy.abs() ? dx.abs() : dy.abs();
  final int steps = span.clamp(1, 4096);
  final int cap = (thickness / 2).round();
  for (int step = 0; step <= steps; step++) {
    final double t = step / steps;
    final int x = (x1 + dx * t).round();
    final int y = (y1 + dy * t).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: cap,
      color: color,
      antialias: true,
    );
  }
}

int _stableHash(String input) {
  int hash = 2166136261;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Color _rgb(int r, int g, int b) => img.ColorRgba8(r, g, b, 255);

img.Color _rgba(int r, int g, int b, int a) => img.ColorRgba8(r, g, b, a);
