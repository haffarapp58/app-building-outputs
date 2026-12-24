import 'package:flutter/material.dart';

class BookPaginator {
  const BookPaginator._();

  static List<String> paginate({
    required String text,
    required TextStyle style,
    required double width,
    required double height,
    required TextScaler textScaler,
    required TextAlign textAlign,
  }) {
    final List<String> blocks = text
        .split('\n\n')
        .map((String paragraph) => paragraph.trim())
        .where((String paragraph) => paragraph.isNotEmpty)
        .toList(growable: true);
    if (blocks.isEmpty) return <String>[''];
    if (width <= 0 || height <= 0) return <String>[text];

    final List<String> pages = <String>[];
    int index = 0;

    while (index < blocks.length) {
      String current = blocks[index];
      if (!_fits(
        current,
        style: style,
        width: width,
        height: height,
        textScaler: textScaler,
        textAlign: textAlign,
      )) {
        final (String, String)? split = _splitLongBlock(
          current,
          style: style,
          width: width,
          height: height,
          textScaler: textScaler,
          textAlign: textAlign,
        );
        if (split != null) {
          pages.add(split.$1);
          blocks[index] = split.$2;
          continue;
        }
        pages.add(current);
        index++;
        continue;
      }

      int last = index;
      while (last + 1 < blocks.length) {
        final String candidate = '$current\n\n${blocks[last + 1]}';
        if (!_fits(
          candidate,
          style: style,
          width: width,
          height: height,
          textScaler: textScaler,
          textAlign: textAlign,
        )) {
          break;
        }
        last++;
        current = candidate;
      }
      pages.add(current);
      index = last + 1;
    }

    return pages.isEmpty ? <String>[''] : pages;
  }

  static (String, String)? _splitLongBlock(
    String block, {
    required TextStyle style,
    required double width,
    required double height,
    required TextScaler textScaler,
    required TextAlign textAlign,
  }) {
    final List<String> words = block
        .split(' ')
        .where((String word) => word.isNotEmpty)
        .toList(growable: false);
    if (words.length < 2) return null;

    int low = 1;
    int high = words.length - 1;
    int best = 0;
    while (low <= high) {
      final int mid = (low + high) ~/ 2;
      final String candidate = words.sublist(0, mid + 1).join(' ');
      if (_fits(
        candidate,
        style: style,
        width: width,
        height: height,
        textScaler: textScaler,
        textAlign: textAlign,
      )) {
        best = mid + 1;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    if (best == 0 || best >= words.length) return null;
    return (
      words.sublist(0, best).join(' '),
      words.sublist(best).join(' '),
    );
  }

  static bool _fits(
    String candidate, {
    required TextStyle style,
    required double width,
    required double height,
    required TextScaler textScaler,
    required TextAlign textAlign,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: candidate, style: style),
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
      textScaler: textScaler,
      maxLines: null,
    );
    painter.layout(maxWidth: width);
    final double measured = painter.height;
    painter.dispose();
    return measured <= height;
  }
}
