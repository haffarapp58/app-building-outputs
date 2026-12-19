import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _supersample = 2;
const int _canvasSize = _outputSize * _supersample;

class _Palette {
  const _Palette({
    required this.start,
    required this.end,
    required this.accent,
    required this.mint,
    required this.ink,
    required this.card,
  });

  final int start;
  final int end;
  final int accent;
  final int mint;
  final int ink;
  final int card;
}

const List<_Palette> _palettes = [
  _Palette(
    start: 0x5648E6,
    end: 0x2B1A7A,
    accent: 0xFFC857,
    mint: 0x5FE3B0,
    ink: 0x241B63,
    card: 0xFAF8FF,
  ),
  _Palette(
    start: 0x6A43E3,
    end: 0x321A82,
    accent: 0xFFBE6B,
    mint: 0x6CE5C2,
    ink: 0x291B66,
    card: 0xFAF8FF,
  ),
  _Palette(
    start: 0x3D5BE8,
    end: 0x291C82,
    accent: 0xFFD166,
    mint: 0x64E0B4,
    ink: 0x1F195E,
    card: 0xF9F8FF,
  ),
  _Palette(
    start: 0x4B3FD6,
    end: 0x31217F,
    accent: 0xFFB589,
    mint: 0x63E2B7,
    ink: 0x231A5F,
    card: 0xFAF8FF,
  ),
];

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final seed = _stableHash('$name|$style');
  final palette = _palettes[seed % _palettes.length];

  final fullIcon = _render(seed: seed, palette: palette, withBackground: true);
  final foreground =
      _render(seed: seed, palette: palette, withBackground: false);

  _writePng('assets/icon/app_icon.png', fullIcon);
  _writePng('assets/icon/app_icon_foreground.png', foreground);
  stdout.writeln(
    'Wrote assets/icon/app_icon.png (${fullIcon.width}x${fullIcon.height})',
  );
  stdout.writeln(
    'Wrote assets/icon/app_icon_foreground.png (${foreground.width}x${foreground.height})',
  );
}

int _stableHash(String input) {
  var hash = 0x811C9DC5;
  for (final code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

img.Image _render({
  required int seed,
  required _Palette palette,
  required bool withBackground,
}) {
  final canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  if (withBackground) {
    _paintBackground(canvas, palette, seed);
  } else {
    img.fill(canvas, color: _color(0x000000, 0));
  }
  _paintSymbol(canvas, palette);

  return img.copyResize(
    canvas,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.average,
    linearBlend: true,
  );
}

void _paintBackground(img.Image canvas, _Palette palette, int seed) {
  final start = _rgb(palette.start);
  final end = _rgb(palette.end);
  final width = canvas.width;
  final height = canvas.height;

  for (var y = 0; y < height; y++) {
    final ty = y / (height - 1);
    for (var x = 0; x < width; x++) {
      final tx = x / (width - 1);
      final t = (tx * 0.42 + ty * 0.58).clamp(0.0, 1.0);
      final r = (start[0] + (end[0] - start[0]) * t).round();
      final g = (start[1] + (end[1] - start[1]) * t).round();
      final b = (start[2] + (end[2] - start[2]) * t).round();
      canvas.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  final offsetX = ((seed >> 8) % 81) - 40;
  final offsetY = ((seed >> 16) % 81) - 40;

  _circle(
    canvas,
    884 + offsetX,
    128 + offsetY,
    380,
    _color(palette.accent, 48),
  );
  _circle(
    canvas,
    92 - offsetX * 0.5,
    956 - offsetY * 0.5,
    440,
    _color(palette.mint, 36),
  );
  _circle(
    canvas,
    74 + offsetX * 0.3,
    92 + offsetY * 0.3,
    104,
    _color(0xFFFFFF, 16),
  );
  _circle(
    canvas,
    954 - offsetX * 0.25,
    628 - offsetY * 0.25,
    150,
    _color(palette.mint, 24),
  );
}

void _paintSymbol(img.Image canvas, _Palette palette) {
  final ink = _color(palette.ink);
  final card = _color(palette.card);
  final mint = _color(palette.mint);
  final accent = _color(palette.accent);

  _roundedRect(
    canvas,
    228,
    246,
    766,
    842,
    118,
    _color(0x140A2E, 58),
  );
  _roundedRect(
    canvas,
    232,
    230,
    760,
    822,
    112,
    _color(0x140A2E, 42),
  );
  _roundedRect(canvas, 236, 212, 748, 792, 100, card);

  final rows = <({double y, double lineEnd, bool done})>[
    (y: 360, lineEnd: 684, done: true),
    (y: 492, lineEnd: 652, done: true),
    (y: 624, lineEnd: 596, done: false),
  ];

  for (final row in rows) {
    if (row.done) {
      _circle(canvas, 350, row.y, 44, mint);
      _thickLine(canvas, 330, row.y + 2, 344, row.y + 16, 10, ink);
      _thickLine(canvas, 344, row.y + 16, 372, row.y - 14, 10, ink);
      _pill(canvas, 432, row.y, row.lineEnd, 28, ink);
    } else {
      _circle(canvas, 350, row.y, 44, _color(palette.ink, 205));
      _circle(canvas, 350, row.y, 31, card);
      _pill(canvas, 432, row.y, row.lineEnd, 28, _color(palette.ink, 74));
    }
  }

  _circle(canvas, 720, 732, 114, _color(0x140A2E, 64));
  _circle(canvas, 716, 722, 108, accent);
  _circle(canvas, 684, 690, 24, _color(0xFFFFFF, 44));
  _thickLine(canvas, 672, 722, 703, 753, 36, ink);
  _thickLine(canvas, 703, 753, 770, 678, 36, ink);
}

int _s(num value) => (value * _supersample).round();

img.Color _color(int rgb, [int alpha = 255]) {
  return img.ColorRgba8(
    (rgb >> 16) & 0xFF,
    (rgb >> 8) & 0xFF,
    rgb & 0xFF,
    alpha,
  );
}

List<int> _rgb(int rgb) => [
      (rgb >> 16) & 0xFF,
      (rgb >> 8) & 0xFF,
      rgb & 0xFF,
    ];

void _circle(
  img.Image canvas,
  num x,
  num y,
  num radius,
  img.Color color,
) {
  img.fillCircle(
    canvas,
    x: _s(x),
    y: _s(y),
    radius: _s(radius),
    color: color,
    antialias: true,
    linearBlend: true,
  );
}

void _roundedRect(
  img.Image canvas,
  num x1,
  num y1,
  num x2,
  num y2,
  num radius,
  img.Color color,
) {
  img.fillRect(
    canvas,
    x1: _s(x1),
    y1: _s(y1),
    x2: _s(x2),
    y2: _s(y2),
    radius: _s(radius),
    color: color,
  );
}

void _pill(
  img.Image canvas,
  num x1,
  num centerY,
  num x2,
  num height,
  img.Color color,
) {
  _roundedRect(
    canvas,
    x1,
    centerY - height / 2,
    x2,
    centerY + height / 2,
    height / 2,
    color,
  );
}

void _thickLine(
  img.Image canvas,
  num x1,
  num y1,
  num x2,
  num y2,
  num thickness,
  img.Color color,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final length = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (length / (thickness * 0.12)).ceil());
  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
    _circle(
      canvas,
      x1 + dx * t,
      y1 + dy * t,
      thickness / 2,
      color,
    );
  }
}

void _writePng(String path, img.Image image) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image));
}
