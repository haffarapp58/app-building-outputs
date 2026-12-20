// Generates the launcher icon for Load 39-1.
//
// Usage: dart run tool/icon_gen.dart "<display name>" "<design style>"
//
// The symbol is a checklist card with two checked rows, one open row and a
// completion badge, drawn from primitives with the `image` package. It follows
// the app's expressive Material 3 palette: indigo surface, white card, green
// checks and a mint badge. Output is fully deterministic.

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

final img.Color _indigo = img.ColorRgba8(0x4B, 0x4D, 0xED, 0xFF);
final img.Color _indigoLight = img.ColorRgba8(0x5D, 0x60, 0xF5, 0xFF);
final img.Color _indigoDark = img.ColorRgba8(0x3D, 0x3F, 0xC8, 0xFF);
final img.Color _indigoDeep = img.ColorRgba8(0x2C, 0x2E, 0x9C, 0xFF);
final img.Color _white = img.ColorRgba8(0xFF, 0xFF, 0xFF, 0xFF);
final img.Color _mint = img.ColorRgba8(0xA1, 0xF4, 0xC8, 0xFF);
final img.Color _forest = img.ColorRgba8(0x00, 0x52, 0x36, 0xFF);
final img.Color _green = img.ColorRgba8(0x17, 0x8A, 0x4C, 0xFF);
final img.Color _barDone = img.ColorRgba8(0x32, 0x34, 0xA8, 0xFF);
final img.Color _barOpen = img.ColorRgba8(0xC9, 0xCA, 0xF2, 0xFF);
final img.Color _ringOpen = img.ColorRgba8(0xA5, 0xA7, 0xE8, 0xFF);

/// Draws in a 1024 x 1024 design space, optionally scaled around the center.
class _Canvas {
  _Canvas(this.image, this.scale);

  final img.Image image;
  final double scale;

  static const double _center = _size / 2;

  int _x(double x) => (_center + (x - _center) * scale).round();

  int _y(double y) => (_center + (y - _center) * scale).round();

  void rect(double x1, double y1, double x2, double y2, double radius, img.Color color) {
    img.fillRect(
      image,
      x1: _x(x1),
      y1: _y(y1),
      x2: _x(x2),
      y2: _y(y2),
      radius: radius * scale,
      color: color,
    );
  }

  void circle(double x, double y, double radius, img.Color color) {
    img.fillCircle(
      image,
      x: _x(x),
      y: _y(y),
      radius: (radius * scale).round(),
      color: color,
      antialias: true,
    );
  }

  /// A ring of the given [thickness], where [radius] is the center line.
  void ring(double x, double y, double radius, double thickness, img.Color color) {
    final double cx = _center + (x - _center) * scale;
    final double cy = _center + (y - _center) * scale;
    final double r = radius * scale;
    final double half = thickness * scale / 2;
    final int steps = math.max(32, (2 * math.pi * r / math.max(1.0, half * 0.5)).ceil());
    for (int i = 0; i < steps; i++) {
      final double angle = 2 * math.pi * i / steps;
      img.fillCircle(
        image,
        x: (cx + r * math.cos(angle)).round(),
        y: (cy + r * math.sin(angle)).round(),
        radius: half.round(),
        color: color,
        antialias: true,
      );
    }
  }

  /// A thick round-capped, round-joined polyline.
  void stroke(List<(double, double)> points, double thickness, img.Color color) {
    final double half = thickness * scale / 2;
    for (int i = 0; i < points.length - 1; i++) {
      final (double ax, double ay) = points[i];
      final (double bx, double by) = points[i + 1];
      final double startX = _center + (ax - _center) * scale;
      final double startY = _center + (ay - _center) * scale;
      final double endX = _center + (bx - _center) * scale;
      final double endY = _center + (by - _center) * scale;
      final double distance = math.sqrt(math.pow(endX - startX, 2) + math.pow(endY - startY, 2));
      final int steps = math.max(1, (distance / math.max(1.0, half * 0.5)).ceil());
      for (int s = 0; s <= steps; s++) {
        final double t = s / steps;
        img.fillCircle(
          image,
          x: (startX + (endX - startX) * t).round(),
          y: (startY + (endY - startY) * t).round(),
          radius: half.round(),
          color: color,
          antialias: true,
        );
      }
    }
  }
}

/// The checklist card, its three rows and the completion badge.
void _drawSymbol(_Canvas c) {
  // Indigo sticker outline so the white card stays readable on any background.
  c.rect(232, 176, 792, 816, 112, _indigo);

  // Soft drop shadow and the white card itself.
  c.rect(262, 214, 782, 814, 92, _indigoDeep);
  c.rect(252, 196, 772, 796, 92, _white);

  // Row 1: checked.
  c.circle(350, 316, 44, _green);
  c.stroke(const <(double, double)>[(330, 317), (344, 331), (372, 303)], 15, _white);
  c.rect(426, 299, 694, 333, 17, _barDone);

  // Row 2: checked.
  c.circle(350, 496, 44, _green);
  c.stroke(const <(double, double)>[(330, 497), (344, 511), (372, 483)], 15, _white);
  c.rect(426, 479, 660, 513, 17, _barDone);

  // Row 3: still open.
  c.ring(350, 676, 38, 12, _ringOpen);
  c.rect(426, 659, 624, 693, 17, _barOpen);

  // Completion badge, overlapping the bottom right corner of the card.
  c.circle(772, 760, 154, _indigo);
  c.circle(772, 760, 138, _mint);
  c.stroke(const <(double, double)>[(716, 762), (756, 802), (830, 718)], 34, _forest);
}

img.Image _renderIcon() {
  final img.Image icon = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(icon, color: _indigo);

  // Tonal shapes add depth to the indigo background.
  img.fillCircle(icon, x: 130, y: 930, radius: 420, color: _indigoDark, antialias: true);
  img.fillCircle(icon, x: 950, y: 90, radius: 330, color: _indigoLight, antialias: true);

  _drawSymbol(_Canvas(icon, 1.0));
  return icon;
}

img.Image _renderForeground() {
  final img.Image foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));

  // 0.64 keeps the whole symbol inside the central 66% adaptive safe zone.
  _drawSymbol(_Canvas(foreground, 0.64));
  return foreground;
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 39-1';
  final String style = args.length > 1 ? args[1] : 'modern';

  final Directory outDir = Directory('assets/icon')..createSync(recursive: true);

  final File iconFile = File('${outDir.path}/app_icon.png');
  iconFile.writeAsBytesSync(img.encodePng(_renderIcon(), level: 6));

  final File foregroundFile = File('${outDir.path}/app_icon_foreground.png');
  foregroundFile.writeAsBytesSync(img.encodePng(_renderForeground(), level: 6));

  stdout.writeln('Generated icons for "$name" ($style):');
  stdout.writeln('  ${iconFile.path} (${_size}x$_size, opaque)');
  stdout.writeln('  ${foregroundFile.path} ($_size x $_size, transparent, 66% safe zone)');
}
