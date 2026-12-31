import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Rgb {
  const _Rgb(this.r, this.g, this.b, [this.a = 255]);

  final int r;
  final int g;
  final int b;
  final int a;
}

double _lerp(num a, num b, double t) => a + (b - a) * t;

int _clampInt(num value, int low, int high) => value.clamp(low, high).toInt();

double _coverage(double signedDistance) =>
    (0.5 - signedDistance).clamp(0.0, 1.0).toDouble();

double _sdRoundRect(
  double px,
  double py,
  double left,
  double top,
  double right,
  double bottom,
  double tl,
  double tr,
  double br,
  double bl,
) {
  final cx = (left + right) / 2;
  final cy = (top + bottom) / 2;
  final hw = (right - left) / 2;
  final hh = (bottom - top) / 2;
  final qx = px - cx;
  final qy = py - cy;
  final double radius;
  if (qx < 0) {
    radius = qy < 0 ? tl : bl;
  } else {
    radius = qy < 0 ? tr : br;
  }
  final dx = qx.abs() - (hw - radius);
  final dy = qy.abs() - (hh - radius);
  final ax = math.max(dx, 0.0);
  final ay = math.max(dy, 0.0);
  return math.sqrt(ax * ax + ay * ay) +
      math.min(math.max(dx, dy), 0.0) -
      radius;
}

double _segmentDistance(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final pax = px - ax;
  final pay = py - ay;
  final bax = bx - ax;
  final bay = by - ay;
  final denominator = bax * bax + bay * bay;
  final h = denominator == 0
      ? 0.0
      : ((pax * bax + pay * bay) / denominator).clamp(0.0, 1.0).toDouble();
  final dx = pax - bax * h;
  final dy = pay - bay * h;
  return math.sqrt(dx * dx + dy * dy);
}

class _Canvas {
  _Canvas(this.size) : pixels = Uint8List(size * size * 4);

  final int size;
  final Uint8List pixels;

  void _blend(int x, int y, _Rgb color, double coverage) {
    if (coverage <= 0 || color.a <= 0) return;
    final sourceAlpha = coverage.clamp(0.0, 1.0).toDouble() * (color.a / 255.0);
    if (sourceAlpha <= 0) return;
    final index = (y * size + x) * 4;
    final destinationAlpha = pixels[index + 3] / 255.0;
    final outAlpha = sourceAlpha + destinationAlpha * (1 - sourceAlpha);
    if (outAlpha <= 0) return;
    final dr = pixels[index] / 255.0;
    final dg = pixels[index + 1] / 255.0;
    final db = pixels[index + 2] / 255.0;
    final sr = color.r / 255.0;
    final sg = color.g / 255.0;
    final sb = color.b / 255.0;
    final outR =
        (sr * sourceAlpha + dr * destinationAlpha * (1 - sourceAlpha)) /
        outAlpha;
    final outG =
        (sg * sourceAlpha + dg * destinationAlpha * (1 - sourceAlpha)) /
        outAlpha;
    final outB =
        (sb * sourceAlpha + db * destinationAlpha * (1 - sourceAlpha)) /
        outAlpha;
    pixels[index] = (outR * 255).round().clamp(0, 255);
    pixels[index + 1] = (outG * 255).round().clamp(0, 255);
    pixels[index + 2] = (outB * 255).round().clamp(0, 255);
    pixels[index + 3] = (outAlpha * 255).round().clamp(0, 255);
  }

  void paintBackground({
    required _Rgb top,
    required _Rgb bottom,
    required _Rgb glow,
    required _Rgb accent,
    required double glowX,
    required double glowY,
  }) {
    for (var y = 0; y < size; y++) {
      final ny = y / (size - 1);
      for (var x = 0; x < size; x++) {
        final nx = x / (size - 1);
        final t = (nx * 0.42 + ny * 0.58).clamp(0.0, 1.0).toDouble();
        var r = _lerp(top.r, bottom.r, t);
        var g = _lerp(top.g, bottom.g, t);
        var b = _lerp(top.b, bottom.b, t);

        final dx = x - glowX;
        final dy = y - glowY;
        final distance = math.sqrt(dx * dx + dy * dy);
        final glowFactor = (1 - distance / 640.0).clamp(0.0, 1.0).toDouble();
        final glowMix = glowFactor * glowFactor * 0.55;
        r = _lerp(r, glow.r, glowMix);
        g = _lerp(g, glow.g, glowMix);
        b = _lerp(b, glow.b, glowMix);

        final vx = x - 40.0;
        final vy = y - 1000.0;
        final vd = math.sqrt(vx * vx + vy * vy);
        final vignette = (1 - vd / 560.0).clamp(0.0, 1.0).toDouble();
        final vignetteMix = vignette * vignette * 0.35;
        r = _lerp(r, bottom.r, vignetteMix);
        g = _lerp(g, bottom.g, vignetteMix);
        b = _lerp(b, bottom.b, vignetteMix);

        final index = (y * size + x) * 4;
        pixels[index] = r.round().clamp(0, 255);
        pixels[index + 1] = g.round().clamp(0, 255);
        pixels[index + 2] = b.round().clamp(0, 255);
        pixels[index + 3] = 255;
      }
    }

    ring(
      cx: glowX + 40,
      cy: glowY - 10,
      outer: 368,
      inner: 360,
      color: const _Rgb(255, 255, 255, 22),
    );
    ring(
      cx: glowX + 40,
      cy: glowY - 10,
      outer: 486,
      inner: 480,
      color: const _Rgb(255, 255, 255, 15),
    );
    circle(
      cx: 950,
      cy: 944,
      radius: 300,
      color: _Rgb(accent.r, accent.g, accent.b, 18),
    );
    circle(cx: 70, cy: 880, radius: 250, color: const _Rgb(255, 255, 255, 9));
  }

  void roundRect({
    required double left,
    required double top,
    required double right,
    required double bottom,
    required _Rgb color,
    double tl = 0,
    double tr = 0,
    double br = 0,
    double bl = 0,
  }) {
    final x0 = _clampInt((left - 1).floor(), 0, size - 1);
    final x1 = _clampInt((right + 1).ceil(), 0, size - 1);
    final y0 = _clampInt((top - 1).floor(), 0, size - 1);
    final y1 = _clampInt((bottom + 1).ceil(), 0, size - 1);
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        final distance = _sdRoundRect(
          x + 0.5,
          y + 0.5,
          left,
          top,
          right,
          bottom,
          tl,
          tr,
          br,
          bl,
        );
        final coverage = _coverage(distance);
        if (coverage > 0) _blend(x, y, color, coverage);
      }
    }
  }

  void circle({
    required double cx,
    required double cy,
    required double radius,
    required _Rgb color,
  }) {
    final x0 = _clampInt((cx - radius - 1).floor(), 0, size - 1);
    final x1 = _clampInt((cx + radius + 1).ceil(), 0, size - 1);
    final y0 = _clampInt((cy - radius - 1).floor(), 0, size - 1);
    final y1 = _clampInt((cy + radius + 1).ceil(), 0, size - 1);
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        final dx = x + 0.5 - cx;
        final dy = y + 0.5 - cy;
        final distance = math.sqrt(dx * dx + dy * dy) - radius;
        final coverage = _coverage(distance);
        if (coverage > 0) _blend(x, y, color, coverage);
      }
    }
  }

  void ring({
    required double cx,
    required double cy,
    required double outer,
    required double inner,
    required _Rgb color,
  }) {
    final x0 = _clampInt((cx - outer - 1).floor(), 0, size - 1);
    final x1 = _clampInt((cx + outer + 1).ceil(), 0, size - 1);
    final y0 = _clampInt((cy - outer - 1).floor(), 0, size - 1);
    final y1 = _clampInt((cy + outer + 1).ceil(), 0, size - 1);
    final middle = (outer + inner) / 2;
    final halfWidth = (outer - inner) / 2;
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        final dx = x + 0.5 - cx;
        final dy = y + 0.5 - cy;
        final distance = math.sqrt(dx * dx + dy * dy);
        final signed = (distance - middle).abs() - halfWidth;
        final coverage = _coverage(signed);
        if (coverage > 0) _blend(x, y, color, coverage);
      }
    }
  }

  void capsule({
    required double ax,
    required double ay,
    required double bx,
    required double by,
    required double thickness,
    required _Rgb color,
  }) {
    final half = thickness / 2;
    final x0 = _clampInt((math.min(ax, bx) - half - 1).floor(), 0, size - 1);
    final x1 = _clampInt((math.max(ax, bx) + half + 1).ceil(), 0, size - 1);
    final y0 = _clampInt((math.min(ay, by) - half - 1).floor(), 0, size - 1);
    final y1 = _clampInt((math.max(ay, by) + half + 1).ceil(), 0, size - 1);
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        final distance =
            _segmentDistance(x + 0.5, y + 0.5, ax, ay, bx, by) - half;
        final coverage = _coverage(distance);
        if (coverage > 0) _blend(x, y, color, coverage);
      }
    }
  }

  img.Image toImage() {
    final image = img.Image(width: size, height: size, numChannels: 4);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final index = (y * size + x) * 4;
        image.setPixelRgba(
          x,
          y,
          pixels[index],
          pixels[index + 1],
          pixels[index + 2],
          pixels[index + 3],
        );
      }
    }
    return image;
  }
}

class _SymbolPainter {
  _SymbolPainter({
    required this.canvas,
    required this.scale,
    required this.accent,
    required this.accentDeep,
  });

  final _Canvas canvas;
  final double scale;
  final _Rgb accent;
  final _Rgb accentDeep;

  static const _Rgb cream = _Rgb(255, 248, 234);
  static const _Rgb creamShade = _Rgb(244, 231, 207);
  static const _Rgb ink = _Rgb(7, 54, 43);

  double _x(double value) => 512 + (value - 512) * scale;
  double _y(double value) => 512 + (value - 512) * scale;
  double _s(double value) => value * scale;

  void _roundRect(
    double left,
    double top,
    double right,
    double bottom,
    _Rgb color, {
    double tl = 0,
    double tr = 0,
    double br = 0,
    double bl = 0,
  }) {
    canvas.roundRect(
      left: _x(left),
      top: _y(top),
      right: _x(right),
      bottom: _y(bottom),
      color: color,
      tl: _s(tl),
      tr: _s(tr),
      br: _s(br),
      bl: _s(bl),
    );
  }

  void _circle(double cx, double cy, double radius, _Rgb color) {
    canvas.circle(cx: _x(cx), cy: _y(cy), radius: _s(radius), color: color);
  }

  void _line(
    double ax,
    double ay,
    double bx,
    double by,
    double thickness,
    _Rgb color,
  ) {
    canvas.capsule(
      ax: _x(ax),
      ay: _y(ay),
      bx: _x(bx),
      by: _y(by),
      thickness: _s(thickness),
      color: color,
    );
  }

  void paint() {
    // Shop body.
    _roundRect(282, 430, 742, 792, cream, br: 52, bl: 52);
    _roundRect(282, 748, 742, 792, creamShade, br: 52, bl: 52);

    // Left display window with a tiny rising bar chart.
    _roundRect(318, 532, 432, 660, ink, tl: 18, tr: 18, br: 18, bl: 18);
    _roundRect(341, 620, 357, 642, accent, tl: 5, tr: 5);
    _roundRect(367, 606, 383, 642, accent, tl: 5, tr: 5);
    _roundRect(393, 590, 409, 642, accent, tl: 5, tr: 5);

    // Right display window with a rising sales trend arrow.
    _roundRect(604, 532, 706, 660, ink, tl: 18, tr: 18, br: 18, bl: 18);
    _line(628, 624, 648, 606, 9, accent);
    _line(648, 606, 664, 618, 9, accent);
    _line(664, 618, 688, 590, 9, accent);
    _line(688, 590, 671, 590, 9, accent);
    _line(688, 590, 688, 607, 9, accent);

    // Arched door and brass knob.
    _roundRect(452, 572, 576, 792, ink, tl: 62, tr: 62);
    _circle(550, 694, 9, accent);

    // Striped canopy with five scallops.
    _roundRect(236, 300, 788, 446, cream, tl: 46, tr: 46);
    const stripeWidth = (788.0 - 236.0) / 5.0;
    for (final index in <int>[1, 3]) {
      final left = 236 + stripeWidth * index;
      _roundRect(left, 300, left + stripeWidth, 446, accent);
    }
    for (var index = 0; index < 5; index++) {
      final cx = 236 + stripeWidth * (index + 0.5);
      final isAccent = index.isOdd;
      _circle(cx, 446, stripeWidth / 2, isAccent ? accent : cream);
    }

    // "Plus" badge announcing the app's extra sales tracking.
    _circle(746, 286, 94, cream);
    _circle(746, 286, 77, accentDeep);
    _roundRect(
      746 - 42,
      286 - 14,
      746 + 42,
      286 + 14,
      ink,
      tl: 14,
      tr: 14,
      br: 14,
      bl: 14,
    );
    _roundRect(
      746 - 14,
      286 - 42,
      746 + 14,
      286 + 42,
      ink,
      tl: 14,
      tr: 14,
      br: 14,
      bl: 14,
    );
  }
}

int _stableHash(String value) {
  var hash = 17;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

img.Image _render({
  required bool foreground,
  required double accentSeed,
  required _Rgb accent,
  required _Rgb accentDeep,
}) {
  final canvas = _Canvas(_size);
  if (!foreground) {
    canvas.paintBackground(
      top: const _Rgb(14, 109, 83),
      bottom: const _Rgb(5, 54, 42),
      glow: const _Rgb(31, 139, 110),
      accent: accent,
      glowX: accentSeed,
      glowY: 138,
    );
  }
  _SymbolPainter(
    canvas: canvas,
    scale: foreground ? 0.72 : 0.9,
    accent: accent,
    accentDeep: accentDeep,
  ).paint();
  return canvas.toImage();
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'دكان بلس';
  final style = args.length > 1 ? args[1] : 'Modern Material 3';
  final hash = _stableHash('$name|$style');

  const palettes = <List<_Rgb>>[
    <_Rgb>[_Rgb(255, 182, 92), _Rgb(240, 150, 60)],
    <_Rgb>[_Rgb(255, 195, 104), _Rgb(241, 158, 62)],
    <_Rgb>[_Rgb(255, 174, 84), _Rgb(236, 140, 54)],
  ];
  final palette = palettes[hash % palettes.length];
  final accent = palette[0];
  final accentDeep = palette[1];
  final glowSeed = 776.0 + (hash % 5) * 12.0;

  final full = _render(
    foreground: false,
    accentSeed: glowSeed,
    accent: accent,
    accentDeep: accentDeep,
  );
  final foreground = _render(
    foreground: true,
    accentSeed: glowSeed,
    accent: accent,
    accentDeep: accentDeep,
  );

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(full, level: 6));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));
  stdout.writeln(
    'Generated storefront + plus icon for "$name" in style "$style".',
  );
}
