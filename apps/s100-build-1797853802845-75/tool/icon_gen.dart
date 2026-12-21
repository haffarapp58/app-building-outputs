import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

final img.ColorRgba8 _background = img.ColorRgba8(0x00, 0x4F, 0x52, 0xFF);
final img.ColorRgba8 _track = img.ColorRgba8(0x2C, 0x7A, 0x7B, 0xFF);
final img.ColorRgba8 _check = img.ColorRgba8(0xF2, 0xFF, 0xFA, 0xFF);
final List<img.ColorRgba8> _accents = <img.ColorRgba8>[
  img.ColorRgba8(0x9B, 0xE7, 0xD0, 0xFF),
  img.ColorRgba8(0xFF, 0xD2, 0x7D, 0xFF),
  img.ColorRgba8(0xFF, 0xB4, 0xA8, 0xFF),
];

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 75';
  final String style = args.length > 1 ? args[1] : 'modern';
  final img.ColorRgba8 accent = _accentFor(name, style);

  final img.Image full = img.Image(width: 1024, height: 1024, numChannels: 4);
  _paintFull(full, accent);
  _write('assets/icon/app_icon.png', full);

  final img.Image foreground =
      img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _paintForeground(foreground, accent);
  _write('assets/icon/app_icon_foreground.png', foreground);
}

img.ColorRgba8 _accentFor(String name, String style) {
  final int value = _checksum('$name|$style');
  return _accents[value % _accents.length];
}

int _checksum(String value) {
  var hash = 7;
  for (final int unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

void _paintFull(img.Image image, img.ColorRgba8 accent) {
  img.fill(image, color: _background);
  img.fillCircle(
    image,
    x: 512,
    y: 512,
    radius: 470,
    color: _mix(_background, accent, 0.10),
    antialias: true,
  );
  _paintSymbol(image, accent, 512, 512, 300);
}

void _paintForeground(img.Image image, img.ColorRgba8 accent) {
  img.fillCircle(
    image,
    x: 512,
    y: 512,
    radius: 315,
    color: _background,
    antialias: true,
  );
  _paintSymbol(image, accent, 512, 512, 240);
}

void _paintSymbol(
  img.Image image,
  img.ColorRgba8 accent,
  double cx,
  double cy,
  double radius,
) {
  final double thickness = radius * 0.15;

  _arc(image, cx, cy, radius, 0, 360, thickness, _track);
  _arc(image, cx, cy, radius, -90, 270, thickness * 1.05, accent);

  final double endAngle = (-90 + 270) * math.pi / 180.0;
  img.fillCircle(
    image,
    x: (cx + radius * math.cos(endAngle)).round(),
    y: (cy + radius * math.sin(endAngle)).round(),
    radius: (thickness * 0.72).round(),
    color: _check,
    antialias: true,
  );

  _checkMark(image, cx, cy, radius, thickness * 1.05, _check);
}

void _arc(
  img.Image image,
  double cx,
  double cy,
  double radius,
  double startDegrees,
  double sweepDegrees,
  double thickness,
  img.Color color,
) {
  final double arcLength = math.pi * radius * sweepDegrees.abs() / 180.0;
  final int steps = math.max(8, (arcLength / 2.0).round());
  final int brush = (thickness / 2.0).round();

  for (var index = 0; index <= steps; index++) {
    final double degrees = startDegrees + sweepDegrees * index / steps;
    final double radians = degrees * math.pi / 180.0;
    img.fillCircle(
      image,
      x: (cx + radius * math.cos(radians)).round(),
      y: (cy + radius * math.sin(radians)).round(),
      radius: brush,
      color: color,
      antialias: true,
    );
  }
}

void _checkMark(
  img.Image image,
  double cx,
  double cy,
  double scale,
  double thickness,
  img.Color color,
) {
  final math.Point<double> first = _point(cx, cy, -0.36, 0.02, scale);
  final math.Point<double> corner = _point(cx, cy, -0.09, 0.28, scale);
  final math.Point<double> last = _point(cx, cy, 0.42, -0.18, scale);

  _segment(image, first, corner, thickness, color);
  _segment(image, corner, last, thickness, color);
}

void _segment(
  img.Image image,
  math.Point<double> a,
  math.Point<double> b,
  double thickness,
  img.Color color,
) {
  final double dx = b.x - a.x;
  final double dy = b.y - a.y;
  final double distance = math.sqrt(dx * dx + dy * dy);
  final int steps = math.max(2, (distance / 1.5).round());
  final int brush = math.max(1, (thickness / 2.0).round());

  for (var index = 0; index <= steps; index++) {
    final double t = index / steps;
    img.fillCircle(
      image,
      x: (a.x + dx * t).round(),
      y: (a.y + dy * t).round(),
      radius: brush,
      color: color,
      antialias: true,
    );
  }
}

math.Point<double> _point(
  double cx,
  double cy,
  double dx,
  double dy,
  double scale,
) {
  return math.Point<double>(cx + dx * scale, cy + dy * scale);
}

img.ColorRgba8 _mix(img.Color a, img.Color b, double t) {
  return img.ColorRgba8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
    (a.a + (b.a - a.a) * t).round(),
  );
}

void _write(String path, img.Image image) {
  final File file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image));
  stdout.writeln('Wrote $path');
}
