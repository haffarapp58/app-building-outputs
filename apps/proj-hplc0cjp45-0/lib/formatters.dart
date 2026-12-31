const List<String> _weekdays = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _months = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

String _groupThousands(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String formatMoney(num value, {bool decimals = true}) {
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(decimals ? 2 : 0);
  final parts = fixed.split('.');
  final whole = _groupThousands(parts.first);
  final body = parts.length > 1 ? '$whole.${parts[1]}' : whole;
  return negative ? '-$body' : body;
}

String money(num value, {bool decimals = true}) =>
    '${formatMoney(value, decimals: decimals)} ر.س';

String formatCount(int value) {
  final grouped = _groupThousands(value.abs().toString());
  return value < 0 ? '-$grouped' : grouped;
}

String formatFullDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]}، ${date.day} ${_months[date.month - 1]}';

String formatTime(DateTime date) {
  final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour < 12 ? 'ص' : 'م';
  return '$hour12:$minute $suffix';
}

String dayKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String dayLabel(DateTime date, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'اليوم';
  if (difference == 1) return 'أمس';
  return formatFullDate(date);
}

String salesCountLabel(int count) {
  if (count == 1) return 'عملية واحدة';
  if (count >= 2 && count <= 10) return '$count عمليات';
  return '$count عملية';
}
