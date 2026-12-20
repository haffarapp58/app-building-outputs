import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 41-1';
  final style = args.length > 1 ? args[1] : 'modern';
  final accent = _accentFor(style);
  final shift = _sparkleShift(name);

  final icon = _render(background: true, accent: accent, shift: shift);
  final foreground = _render(background: false, accent: accent, shift: shift);

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 9));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 9));
}

_Color _accentFor(String style) {
  final value = style.toLowerCase();
  if (value.contains('playful') || value.contains('warm')) {
    return const _Color(0xF2, 0x8C, 0x66);
  }
  if (value.contains('calm') || value.contains('cool')) {
    return const _Color(0x9F, 0xE3, 0xC2);
  }
  return const _Color(0xF2, 0xB4, 0x5E);
}

double _sparkleShift(String name) {
  final seed = name.codeUnits.fold<int>(0, (sum, value) => sum + value);
  return ((seed % 5) - 2) * 2.5;
}

img.Image _render({
  required bool background,
  required _Color accent,
  required double shift,
}) {
  final image = img.Image(width: 1024, height: 1024, numChannels: 4);

  if (background) {
    const top = _Color(0x11, 0x38, 0x2A);
    const bottom = _Color(0x2D, 0x6A, 0x51);
    for (var y = 0; y < image.height; y += 1) {
      for (var x = 0; x < image.width; x += 1) {
        final t = ((x * 0.28 + y * 0.72) / 1024).clamp(0.0, 1.0);
        var r = _mix(top.r, bottom.r, t);
        var g = _mix(top.g, bottom.g, t);
        var b = _mix(top.b, bottom.b, t);

        final glowOne = (1 - _distance(x, y, 792, 214) / 620).clamp(0.0, 1.0);
        r = r + 0x9F * glowOne * 0.14;
        g = g + 0xE3 * glowOne * 0.14;
        b = b + 0xC2 * glowOne * 0.14;

        final glowTwo = (1 - _distance(x, y, 150, 930) / 520).clamp(0.0, 1.0);
        r = r + accent.r * glowTwo * 0.07;
        g = g + accent.g * glowTwo * 0.07;
        b = b + accent.b * glowTwo * 0.07;

        image.setPixelRgba(
          x,
          y,
          r.clamp(0, 255),
          g.clamp(0, 255),
          b.clamp(0, 255),
          255,
        );
      }
    }

    _paint(
      image,
      (x, y) => (_distance(x, y, 862, 120) - 382).abs() - 2.5,
      const _Color(0xBF, 0xF2, 0xD8),
      0.09,
    );
    _paint(
      image,
      (x, y) => (_distance(x, y, 120, 934) - 310).abs() - 2.5,
      const _Color(0xF2, 0xB4, 0x5E),
      0.08,
    );
  }

  _drawSymbol(image, accent, shift);
  return image;
}

void _drawSymbol(img.Image image, _Color accent, double shift) {
  const dark = _Color(0x10, 0x38, 0x2A);
  const cream = _Color(0xF8, 0xF2, 0xE4);
  const green = _Color(0x2F, 0x7D, 0x5C);
  const softGreen = _Color(0x5B, 0x86, 0x71);
  const muted = _Color(0xA9, 0xC0, 0xB3);

  _paint(
    image,
    (x, y) => _roundedRect(x, y, 512, 512, 284, 294, 124),
    const _Color(0x9F, 0xE3, 0xC2),
    0.38,
  );
  _paint(image, (x, y) => _roundedRect(x, y, 512, 512, 276, 286, 118), dark, 1);

  _paint(
    image,
    (x, y) => _roundedRect(x, y, 512, 526, 214, 232, 78),
    const _Color(0x00, 0x00, 0x00),
    0.18,
  );
  _paint(image, (x, y) => _roundedRect(x, y, 512, 512, 214, 232, 78), cream, 1);

  _paint(
    image,
    (x, y) => _distance(x, y, 748 + shift, 292 - shift) - 30,
    accent,
    1,
  );
  _paint(
    image,
    (x, y) => _distance(x, y, 748 + shift, 292 - shift) - 12,
    cream,
    0.9,
  );

  _paint(image, (x, y) => _distance(x, y, 374, 398) - 34, green, 1);
  _paint(
    image,
    (x, y) =>
        math.min(
          _segment(x, y, 356, 398, 369, 411),
          _segment(x, y, 369, 411, 396, 382),
        ) -
        7,
    cream,
    1,
  );

  _paint(
    image,
    (x, y) => (_distance(x, y, 374, 512) - 30).abs() - 6,
    softGreen,
    1,
  );
  _paint(
    image,
    (x, y) => (_distance(x, y, 374, 626) - 30).abs() - 6,
    softGreen,
    1,
  );

  _paint(image, (x, y) => _roundedRect(x, y, 552, 398, 122, 11, 11), green, 1);
  _paint(image, (x, y) => _roundedRect(x, y, 552, 512, 122, 11, 11), muted, 1);
  _paint(image, (x, y) => _roundedRect(x, y, 552, 626, 122, 11, 11), muted, 1);
}

void _paint(
  img.Image image,
  double Function(double x, double y) distance,
  _Color color,
  double opacity,
) {
  if (opacity <= 0) {
    return;
  }
  for (var y = 0; y < image.height; y += 1) {
    for (var x = 0; x < image.width; x += 1) {
      final value = distance(x + 0.5, y + 0.5);
      if (value >= 1) {
        continue;
      }
      final coverage = (0.5 - value).clamp(0.0, 1.0);
      if (coverage <= 0) {
        continue;
      }
      _blend(image, x, y, color, opacity * coverage);
    }
  }
}

void _blend(img.Image image, int x, int y, _Color color, double alpha) {
  final source = alpha.clamp(0.0, 1.0);
  final pixel = image.getPixel(x, y);
  final destination = pixel.a.toDouble() / 255;
  final outAlpha = source + destination * (1 - source);
  if (outAlpha <= 0) {
    image.setPixelRgba(x, y, 0, 0, 0, 0);
    return;
  }
  final r =
      (color.r * source + pixel.r * destination * (1 - source)) / outAlpha;
  final g =
      (color.g * source + pixel.g * destination * (1 - source)) / outAlpha;
  final b =
      (color.b * source + pixel.b * destination * (1 - source)) / outAlpha;
  image.setPixelRgba(
    x,
    y,
    r.round().clamp(0, 255),
    g.round().clamp(0, 255),
    b.round().clamp(0, 255),
    (outAlpha * 255).round().clamp(0, 255),
  );
}

double _roundedRect(
  double x,
  double y,
  double cx,
  double cy,
  double halfWidth,
  double halfHeight,
  double radius,
) {
  final qx = (x - cx).abs() - (halfWidth - radius);
  final qy = (y - cy).abs() - (halfHeight - radius);
  final outside = math.sqrt(
    math.pow(math.max(qx, 0), 2) + math.pow(math.max(qy, 0), 2),
  );
  return outside + math.min(math.max(qx, qy), 0) - radius;
}

double _segment(
  double x,
  double y,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final dx = bx - ax;
  final dy = by - ay;
  final lengthSquared = dx * dx + dy * dy;
  final t = lengthSquared == 0
      ? 0.0
      : (((x - ax) * dx + (y - ay) * dy) / lengthSquared).clamp(0.0, 1.0);
  final px = ax + dx * t;
  final py = ay + dy * t;
  return math.sqrt(math.pow(x - px, 2) + math.pow(y - py, 2));
}

double _distance(num x, num y, num cx, num cy) {
  final dx = x - cx;
  final dy = y - cy;
  return math.sqrt(dx * dx + dy * dy).toDouble();
}

double _mix(int start, int end, double amount) {
  return start + (end - start) * amount;
}

class _Color {
  const _Color(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}
