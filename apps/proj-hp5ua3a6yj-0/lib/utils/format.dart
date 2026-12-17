const _arabicIndicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

String arabicDigits(Object value) {
  return value.toString().replaceAllMapped(
        RegExp(r'[0-9]'),
        (match) => _arabicIndicDigits[int.parse(match.group(0)!)],
      );
}

String lineCountLabel(int count) {
  if (count == 1) return 'سطر واحد';
  if (count == 2) return 'سطران';
  if (count <= 10) return '${arabicDigits(count)} أسطر';
  return '${arabicDigits(count)} سطراً';
}

String readingTimeLabel(String text) {
  final words =
      text.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).length;
  final minutes = (words / 170).ceil().clamp(1, 60);
  final label = switch (minutes) {
    1 => 'دقيقة واحدة',
    2 => 'دقيقتان',
    <= 10 => '${arabicDigits(minutes)} دقائق',
    _ => '${arabicDigits(minutes)} دقيقة',
  };
  return 'قراءة في $label';
}
