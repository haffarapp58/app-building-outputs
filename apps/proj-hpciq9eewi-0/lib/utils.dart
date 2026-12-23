int stableHash(String input) {
  var hash = 2166136261;
  for (final code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

String normalizeArabic(String input) {
  final cleaned = input
      .replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي');
  return cleaned.toLowerCase().trim();
}

String formatCount(int value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)} مليون';
  }
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(1)} ألف';
  }
  return '$value';
}

String formatMinutes(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest دقيقة';
  if (rest == 0) return '$hours ساعة';
  return '$hours س $rest د';
}

String formatClock(num seconds) {
  final total = seconds.floor().clamp(0, 359999);
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final secs = total % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  if (hours > 0) return '$hours:${two(minutes)}:${two(secs)}';
  return '${two(minutes)}:${two(secs)}';
}

String clockLabel(num seconds) {
  final total = seconds.floor().clamp(0, 359999);
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  if (hours > 0) return '$hours س ${minutes.toString().padLeft(2, '0')} د';
  if (minutes > 0) return '$minutes دقيقة';
  return '${total % 60} ثانية';
}
