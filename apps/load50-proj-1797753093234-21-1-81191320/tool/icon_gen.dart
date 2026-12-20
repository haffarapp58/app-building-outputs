import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _supersample = 3;

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';

  final background = _buildBackground();
  final foregroundHi = _buildForeground(_size * _supersample);
  final foreground = img.copyResize(
    foregroundHi,
    width: _size,
    height: _size,
    interpolation: img.Interpolation.cubic,
    linearBlend: true,
  );

  img.compositeImage(background, foreground, dstX: 0, dstY: 0);
  final opaque = background.convert(numChannels: 3);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque, level: 6));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln(
    'Generated $displayName icon ($style): '
    '${directory.path}/app_icon.png and app_icon_foreground.png',
  );
}

img.Image _buildBackground() {
  final image = img.Image(width: _size, height: _size, numChannels: 4);

  for (var y = 0; y < _size; y++) {
    final yn = y / (_size - 1);
    for (var x = 0; x < _size; x++) {
      final xn = x / (_size - 1);
      final t = xn * 0.42 + yn * 0.58;

      var r = _mix(0, 12, t);
      var g = _mix(77, 143, t);
      var b = _mix(67, 119, t);

      final glowDistance = _distance(xn, yn, 0.84, 0.14) / 0.5;
      if (glowDistance < 1) {
        final strength = math.pow(1 - glowDistance, 2).toDouble() * 0.32;
        r = _mix(r, 112, strength);
        g = _mix(g, 226, strength);
        b = _mix(b, 192, strength);
      }

      final shadeDistance = _distance(xn, yn, 0.05, 0.97) / 0.62;
      if (shadeDistance < 1) {
        final strength = math.pow(1 - shadeDistance, 1.6).toDouble() * 0.5;
        r = _mix(r, 0, strength);
        g = _mix(g, 44, strength);
        b = _mix(b, 38, strength);
      }

      image.setPixelRgba(
        x,
        y,
        r.round().clamp(0, 255),
        g.round().clamp(0, 255),
        b.round().clamp(0, 255),
        255,
      );
    }
  }

  return image;
}

double _distance(double x, double y, double cx, double cy) {
  final dx = x - cx;
  final dy = y - cy;
  return math.sqrt(dx * dx + dy * dy);
}

double _mix(num from, num to, double amount) => from + (to - from) * amount;

img.Image _buildForeground(int hiSize) {
  final canvas = img.Image(
    width: hiSize,
    height: hiSize,
    numChannels: 4,
  );
  const s = _supersample;

  int p(int value) => value * s;

  void roundedRect(
    int x1,
    int y1,
    int x2,
    int y2,
    int radius,
    img.Color color,
  ) {
    img.fillRect(
      canvas,
      x1: p(x1),
      y1: p(y1),
      x2: p(x2),
      y2: p(y2),
      radius: p(radius),
      color: color,
    );
  }

  final cream = img.ColorRgba8(255, 248, 237, 255);
  final deepTeal = img.ColorRgba8(9, 72, 63, 255);
  final tealFill = img.ColorRgba8(14, 131, 110, 255);
  final tealLine = img.ColorRgba8(11, 107, 93, 255);
  final softMint = img.ColorRgba8(166, 204, 193, 255);
  final gold = img.ColorRgba8(255, 198, 87, 255);

  // Soft shadow, kept inside the 66 percent adaptive safe zone.
  roundedRect(238, 234, 814, 846, 134, img.ColorRgba8(0, 32, 28, 36));
  roundedRect(230, 228, 810, 842, 132, img.ColorRgba8(0, 32, 28, 58));

  // Checklist card.
  roundedRect(224, 212, 800, 824, 128, cream);

  // Golden calendar header with rounded top corners and a straight base.
  roundedRect(224, 212, 800, 480, 128, gold);
  roundedRect(224, 340, 800, 482, 0, cream);

  // Binder rings.
  roundedRect(350, 180, 398, 292, 24, deepTeal);
  roundedRect(626, 180, 674, 292, 24, deepTeal);

  void checkmark(int centerY) {
    final points = <(int, int)>[
      (316, centerY + 2),
      (333, centerY + 19),
      (364, centerY - 17),
    ];
    const thickness = 14;
    for (var i = 0; i < points.length - 1; i++) {
      img.drawLine(
        canvas,
        x1: p(points[i].$1),
        y1: p(points[i].$2),
        x2: p(points[i + 1].$1),
        y2: p(points[i + 1].$2),
        color: cream,
        thickness: thickness * s,
        antialias: true,
        linearBlend: true,
      );
    }
    for (final point in points) {
      img.fillCircle(
        canvas,
        x: p(point.$1),
        y: p(point.$2),
        radius: (thickness * s / 2).round(),
        color: cream,
        antialias: true,
        linearBlend: true,
      );
    }
  }

  // Two checked rows and one still waiting.
  const rowCenters = <int>[464, 582, 700];
  for (var index = 0; index < rowCenters.length; index++) {
    final centerY = rowCenters[index];
    if (index < 2) {
      roundedRect(302, centerY - 38, 378, centerY + 38, 24, tealFill);
      checkmark(centerY);
    } else {
      roundedRect(302, centerY - 38, 378, centerY + 38, 24, tealFill);
      roundedRect(309, centerY - 31, 371, centerY + 31, 17, cream);
    }
  }

  // Habit label bars.
  roundedRect(412, 446, 696, 482, 18, tealLine);
  roundedRect(412, 564, 646, 600, 18, tealLine);
  roundedRect(412, 682, 666, 718, 18, softMint);

  return canvas;
}
