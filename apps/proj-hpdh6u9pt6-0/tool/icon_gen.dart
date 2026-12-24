import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

class _Palette {
  final img.ColorRgb8 gold;
  final img.ColorRgb8 light;
  final img.ColorRgb8 dark;
  final img.ColorRgb8 page;
  final img.ColorRgb8 line;
  final img.ColorRgb8 ribbon;
  final List<int> bgTop;
  final List<int> bgBottom;

  _Palette({
    required this.gold,
    required this.light,
    required this.dark,
    required this.page,
    required this.line,
    required this.ribbon,
    required this.bgTop,
    required this.bgBottom,
  });
}

final List<_Palette> _palettes = [
  _Palette(
    gold: img.ColorRgb8(224, 178, 64),
    light: img.ColorRgb8(247, 216, 130),
    dark: img.ColorRgb8(140, 104, 32),
    page: img.ColorRgb8(248, 238, 214),
    line: img.ColorRgb8(184, 156, 104),
    ribbon: img.ColorRgb8(194, 66, 58),
    bgTop: [30, 23, 8],
    bgBottom: [4, 4, 4],
  ),
  _Palette(
    gold: img.ColorRgb8(217, 142, 62),
    light: img.ColorRgb8(244, 184, 114),
    dark: img.ColorRgb8(136, 79, 28),
    page: img.ColorRgb8(250, 236, 214),
    line: img.ColorRgb8(190, 148, 106),
    ribbon: img.ColorRgb8(46, 125, 116),
    bgTop: [34, 20, 10],
    bgBottom: [5, 4, 3],
  ),
  _Palette(
    gold: img.ColorRgb8(201, 168, 106),
    light: img.ColorRgb8(234, 213, 166),
    dark: img.ColorRgb8(122, 98, 56),
    page: img.ColorRgb8(244, 238, 224),
    line: img.ColorRgb8(170, 152, 118),
    ribbon: img.ColorRgb8(108, 74, 182),
    bgTop: [22, 20, 14],
    bgBottom: [4, 4, 5],
  ),
];

int _hash(String a, String b) {
  var h = 7;
  for (final c in '$a|$b'.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

void _setPixel(img.Image im, int x, int y, int r, int g, int b, [int a = 255]) {
  if (x < 0 || y < 0 || x >= im.width || y >= im.height) return;
  im.setPixelRgba(x, y, r.clamp(0, 255), g.clamp(0, 255), b.clamp(0, 255), a);
}

int _lerp(int a, int b, num t) => (a + (b - a) * t).round();

void _drawBackground(img.Image im, _Palette p) {
  for (var y = 0; y < im.height; y++) {
    final t = y / (im.height - 1);
    final r = _lerp(p.bgTop[0], p.bgBottom[0], t);
    final g = _lerp(p.bgTop[1], p.bgBottom[1], t);
    final b = _lerp(p.bgTop[2], p.bgBottom[2], t);
    for (var x = 0; x < im.width; x++) {
      _setPixel(im, x, y, r, g, b);
    }
  }
  // Soft warm glow behind the symbol.
  final cx = 512.0;
  final cy = 470.0;
  const radius = 560.0;
  final gr = p.gold.r.toInt();
  final gg = p.gold.g.toInt();
  final gb = p.gold.b.toInt();
  for (var y = (cy - radius).toInt(); y < cy + radius; y++) {
    if (y < 0 || y >= im.height) continue;
    for (var x = (cx - radius).toInt(); x < cx + radius; x++) {
      if (x < 0 || x >= im.width) continue;
      final d = math.sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy));
      if (d >= radius) continue;
      final a = math.pow(1 - d / radius, 2.2).toDouble() * 0.22;
      final px = im.getPixel(x, y);
      _setPixel(
        im,
        x,
        y,
        _lerp(px.r.toInt(), gr, a),
        _lerp(px.g.toInt(), gg, a),
        _lerp(px.b.toInt(), gb, a),
      );
    }
  }
}

void _drawSymbol(img.Image im, _Palette p) {
  // Crescent moon: union of discs along an arc, opening to the right.
  final moonCx = 512.0;
  final moonCy = 290.0;
  for (var i = 0; i <= 90; i++) {
    final t = i / 90.0;
    final angle = (60 + 240 * t) * math.pi / 180; // 60deg -> 300deg via 180deg
    final taper = math.pow(math.sin(math.pi * t), 0.7).toDouble();
    final small = 64 * taper;
    if (small < 1) continue;
    final cx = moonCx + 78 * math.cos(angle);
    final cy = moonCy + 78 * math.sin(angle);
    img.fillCircle(
      im,
      x: cx.round(),
      y: cy.round(),
      radius: small.round(),
      color: i.isEven ? p.light : p.gold,
    );
  }
  // Inner highlight crescent for depth.
  for (var i = 0; i <= 50; i++) {
    final t = i / 50.0;
    final angle = (75 + 210 * t) * math.pi / 180;
    final taper = math.pow(math.sin(math.pi * t), 0.8).toDouble();
    final small = 22 * taper;
    if (small < 1) continue;
    final cx = moonCx + 98 * math.cos(angle);
    final cy = moonCy + 76 * math.sin(angle);
    img.fillCircle(
      im,
      x: cx.round(),
      y: cy.round(),
      radius: small.round(),
      color: p.gold,
    );
  }

  // Four-point sparkle stars.
  void sparkle(int cx, int cy, int size, img.ColorRgb8 color) {
    img.drawLine(im, x1: cx, y1: cy - size, x2: cx, y2: cy + size, color: color, thickness: (size * 0.34).round().clamp(2, 40));
    img.drawLine(im, x1: cx - size, y1: cy, x2: cx + size, y2: cy, color: color, thickness: (size * 0.34).round().clamp(2, 40));
    img.fillCircle(im, x: cx, y: cy, radius: (size * 0.3).round(), color: color);
  }

  sparkle(670, 232, 30, p.light);
  sparkle(716, 168, 14, p.gold);
  sparkle(360, 190, 12, p.gold);

  // Open book: base, cover, pages, spine, text lines, ribbon.
  img.fillRect(im, x1: 230, y1: 756, x2: 794, y2: 802, color: p.dark);
  img.fillRect(im, x1: 242, y1: 742, x2: 782, y2: 790, color: p.gold);
  img.fillRect(im, x1: 236, y1: 470, x2: 788, y2: 766, color: p.dark);
  img.fillRect(im, x1: 250, y1: 478, x2: 774, y2: 752, color: p.gold);

  img.fillRect(im, x1: 268, y1: 500, x2: 506, y2: 736, color: p.page);
  img.fillRect(im, x1: 518, y1: 500, x2: 756, y2: 736, color: p.page);
  // Subtle shading on the outer page edges.
  img.fillRect(im, x1: 268, y1: 500, x2: 282, y2: 736, color: p.light);
  img.fillRect(im, x1: 742, y1: 500, x2: 756, y2: 736, color: p.light);

  // Spine.
  img.fillRect(im, x1: 502, y1: 500, x2: 522, y2: 736, color: p.dark);
  img.fillRect(im, x1: 506, y1: 504, x2: 518, y2: 732, color: p.gold);

  // Text lines on both pages.
  for (var i = 0; i < 5; i++) {
    final y = 542 + i * 36;
    final rightShort = i == 4 ? 44 : 0;
    img.drawLine(im, x1: 300, y1: y, x2: 474, y2: y, color: p.line, thickness: 8);
    img.drawLine(im, x1: 550, y1: y, x2: 724 - rightShort, y2: y, color: p.line, thickness: 8);
  }

  // Ribbon bookmark hanging from the top of the book.
  img.fillRect(im, x1: 652, y1: 470, x2: 678, y2: 566, color: p.ribbon);
  img.fillRect(im, x1: 652, y1: 566, x2: 665, y2: 590, color: p.ribbon);
  img.fillRect(im, x1: 665, y1: 566, x2: 678, y2: 590, color: p.ribbon);
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'مكتبة الأدب العربي';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _palettes[_hash(name, style) % _palettes.length];

  final outDir = Directory('assets/icon');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  // Opaque 1024x1024 launcher icon.
  final full = img.Image(width: 1024, height: 1024, numChannels: 4);
  _drawBackground(full, palette);
  _drawSymbol(full, palette);
  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));

  // Transparent 1024x1024 adaptive foreground (symbol inside the central 66%).
  final fg = img.Image(width: 1024, height: 1024, numChannels: 4);
  _drawSymbol(fg, palette);
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(fg));

  stdout.writeln(
      'icon_gen: wrote app_icon.png and app_icon_foreground.png for "$name" ($style)');
}
