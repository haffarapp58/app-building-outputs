import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _center = _size / 2;

const List<int> _deepGreen = <int>[23, 82, 59];
const List<int> _freshGreen = <int>[63, 163, 122];
const List<int> _primaryGreen = <int>[46, 125, 91];
const List<int> _white = <int>[255, 255, 255];
const List<int> _amber = <int>[255, 200, 87];
const List<int> _mint = <int>[155, 231, 196];

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final String name = args[0];
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _stableHash('$name|$style');

  final img.Image background = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintBackground(background);
  _paintSymbol(background, seed);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintSymbol(foreground, seed);

  final Directory outDir = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${outDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated icons for "$name" ($style) in ${outDir.path}');
}

int _stableHash(String input) {
  int hash = 0x811c9dc5;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgba8 _rgba(List<int> c, [int alpha = 255]) =>
    img.ColorRgba8(c[0], c[1], c[2], alpha);

void _paintBackground(img.Image image) {
  for (int y = 0; y < _size; y++) {
    for (int x = 0; x < _size; x++) {
      final double t = (x + y) / (2 * (_size - 1));
      final int r = _lerp(_deepGreen[0], _freshGreen[0], t);
      final int g = _lerp(_deepGreen[1], _freshGreen[1], t);
      final int b = _lerp(_deepGreen[2], _freshGreen[2], t);
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  img.fillCircle(
    image,
    x: 840,
    y: 168,
    radius: 320,
    color: _rgba(_white, 14),
  );
  img.fillCircle(
    image,
    x: 140,
    y: 900,
    radius: 380,
    color: _rgba(const <int>[0, 0, 0], 18),
  );
  img.drawCircle(
    image,
    x: 860,
    y: 860,
    radius: 140,
    color: _rgba(_white, 16),
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 524,
    y: 532,
    radius: 312,
    color: _rgba(const <int>[0, 0, 0], 40),
    antialias: true,
  );
}

void _paintSymbol(img.Image image, int seed) {
  final List<int> accent = seed.isEven ? _amber : _mint;
  final double sweepDegrees = 260 + (seed % 5) * 8.0;

  _drawArc(
    image,
    radius: 326,
    thickness: 18,
    startDegrees: -90,
    sweepDegrees: sweepDegrees,
    color: accent,
  );

  img.fillCircle(
    image,
    x: _center.round(),
    y: _center.round(),
    radius: 306,
    color: _rgba(_white),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _center.round(),
    y: _center.round(),
    radius: 286,
    color: _rgba(_primaryGreen),
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 438,
    y: 400,
    radius: 140,
    color: _rgba(_white, 18),
  );

  const List<List<int>> check = <List<int>>[
    <int>[384, 522],
    <int>[474, 610],
    <int>[650, 414],
  ];
  const double stroke = 56;

  img.drawLine(
    image,
    x1: check[0][0],
    y1: check[0][1],
    x2: check[1][0],
    y2: check[1][1],
    color: _rgba(_white),
    thickness: stroke,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: check[1][0],
    y1: check[1][1],
    x2: check[2][0],
    y2: check[2][1],
    color: _rgba(_white),
    thickness: stroke,
    antialias: true,
  );
  for (final List<int> point in check) {
    img.fillCircle(
      image,
      x: point[0],
      y: point[1],
      radius: (stroke / 2).round(),
      color: _rgba(_white),
      antialias: true,
    );
  }
}

void _drawArc(
  img.Image image, {
  required double radius,
  required double thickness,
  required double startDegrees,
  required double sweepDegrees,
  required List<int> color,
}) {
  const int steps = 96;
  final List<List<double>> points = <List<double>>[];
  for (int i = 0; i <= steps; i++) {
    final double angle =
        (startDegrees + sweepDegrees * i / steps) * math.pi / 180;
    points.add(<double>[
      _center + radius * math.cos(angle),
      _center + radius * math.sin(angle),
    ]);
  }

  for (int i = 0; i < points.length - 1; i++) {
    img.drawLine(
      image,
      x1: points[i][0].round(),
      y1: points[i][1].round(),
      x2: points[i + 1][0].round(),
      y2: points[i + 1][1].round(),
      color: _rgba(color),
      thickness: thickness,
      antialias: true,
    );
  }

  final int capRadius = (thickness / 2).round();
  for (final List<double> point in <List<double>>[points.first, points.last]) {
    img.fillCircle(
      image,
      x: point[0].round(),
      y: point[1].round(),
      radius: capRadius,
      color: _rgba(color),
      antialias: true,
    );
  }
}

int _lerp(int a, int b, double t) => (a + (b - a) * t).round();
