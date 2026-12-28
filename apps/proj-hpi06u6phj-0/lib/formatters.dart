const List<String> _arabicMonths = [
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

String conversationTitleFrom(String text) {
  final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (clean.isEmpty) return 'محادثة جديدة';
  final runes = clean.runes.toList();
  if (runes.length <= 42) return clean;
  return '${String.fromCharCodes(runes.take(42)).trimRight()}…';
}

String _ago(int count, String one, String two, String few, String many) {
  if (count == 1) return 'قبل $one';
  if (count == 2) return 'قبل $two';
  if (count >= 3 && count <= 10) return 'قبل $count $few';
  return 'قبل $count $many';
}

String formatRelativeTime(DateTime date, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final diff = current.difference(date);
  if (diff.isNegative || diff.inSeconds < 60) return 'الآن';
  if (diff.inMinutes < 60) {
    return _ago(diff.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق', 'دقيقة');
  }
  if (diff.inHours < 24) {
    return _ago(diff.inHours, 'ساعة', 'ساعتين', 'ساعات', 'ساعة');
  }
  if (diff.inDays == 1) return 'أمس';
  if (diff.inDays < 7) {
    return _ago(diff.inDays, 'يوم', 'يومين', 'أيام', 'يوماً');
  }
  final month = _arabicMonths[date.month - 1];
  if (current.year == date.year) return '${date.day} $month';
  return '${date.day} $month ${date.year}';
}

String formatClock(DateTime date) {
  final period = date.hour < 12 ? 'ص' : 'م';
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute $period';
}

String formatMessageCount(int count) {
  if (count == 1) return 'رسالة واحدة';
  if (count == 2) return 'رسالتان';
  if (count >= 3 && count <= 10) return '$count رسائل';
  return '$count رسالة';
}
