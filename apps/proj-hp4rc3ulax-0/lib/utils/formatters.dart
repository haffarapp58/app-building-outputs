const String arabicDigitGlyphs = '٠١٢٣٤٥٦٧٨٩';

String toArabicDigits(String input) {
  return input.replaceAllMapped(
    RegExp(r'[0-9]'),
    (match) => arabicDigitGlyphs[int.parse(match.group(0)!)],
  );
}

String formatCount(int value) {
  if (value >= 1000000) {
    final text = (value / 1000000).toStringAsFixed(value >= 10000000 ? 0 : 1);
    return '${toArabicDigits(text).replaceAll('.0', '')} مليون';
  }
  if (value >= 1000) {
    final text = (value / 1000).toStringAsFixed(value >= 10000 ? 0 : 1);
    return '${toArabicDigits(text).replaceAll('.0', '')} ألف';
  }
  return toArabicDigits('$value');
}

List<String> parseTags(String raw) {
  final parts = raw
      .split(RegExp(r'[\s،,]+'))
      .map((part) => part.replaceAll('#', '').trim())
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) {
    return const <String>['لحظتي'];
  }
  return parts.take(4).toList();
}
