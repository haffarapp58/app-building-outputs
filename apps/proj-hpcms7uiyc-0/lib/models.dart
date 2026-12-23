import 'package:flutter/material.dart';

String toArabicDigits(Object value) {
  const western = '0123456789';
  const eastern = '٠١٢٣٤٥٦٧٨٩';
  final text = value.toString();
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    final index = western.indexOf(char);
    buffer.write(index == -1 ? char : eastern[index]);
  }
  return buffer.toString();
}

String normalizeArabic(String input) {
  final buffer = StringBuffer();
  const replacements = <String, String>{
    'أ': 'ا',
    'إ': 'ا',
    'آ': 'ا',
    'ٱ': 'ا',
    'ة': 'ه',
    'ى': 'ي',
    'ؤ': 'و',
    'ئ': 'ي',
    'ـ': '',
  };
  const digitMap = <String, String>{
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
  };
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final code = rune;
    final isDiacritic = (code >= 0x064B && code <= 0x0652) || code == 0x0670;
    if (isDiacritic) continue;
    buffer.write(replacements[char] ?? digitMap[char] ?? char);
  }
  return buffer.toString().toLowerCase().trim();
}

String formatMoney(double value) {
  final negative = value < -0.0001;
  final parts = value.abs().toStringAsFixed(2).split('.');
  final integer = parts.first;
  final grouped = StringBuffer();
  for (var i = 0; i < integer.length; i++) {
    if (i > 0 && (integer.length - i) % 3 == 0) grouped.write(',');
    grouped.write(integer[i]);
  }
  return '${negative ? '-' : ''}$grouped.${parts.last}';
}

double? parseAmount(String input) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final rune in input.trim().runes) {
    final char = String.fromCharCode(rune);
    final arabicIndex = arabic.indexOf(char);
    final persianIndex = persian.indexOf(char);
    if (arabicIndex != -1) {
      buffer.write(arabicIndex);
    } else if (persianIndex != -1) {
      buffer.write(persianIndex);
    } else if (char == '٫' || char == ',') {
      buffer.write('.');
    } else if (char == '٬' || char == ' ' || char == '\u00A0') {
      continue;
    } else {
      buffer.write(char);
    }
  }
  var normalized = buffer.toString();
  if (normalized.contains('.') && normalized.split('.').length > 2) {
    final last = normalized.lastIndexOf('.');
    normalized =
        '${normalized.substring(0, last).replaceAll('.', '')}${normalized.substring(last)}';
  }
  final value = double.tryParse(normalized);
  if (value == null || value.isNaN || value.isInfinite || value <= 0) {
    return null;
  }
  return (value * 100).round() / 100;
}

String formatAmountInput(double value) {
  if ((value - value.roundToDouble()).abs() < 0.0001) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(2);
}

class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.lightColor,
    required this.darkColor,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color lightColor;
  final Color darkColor;

  Color colorFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkColor : lightColor;

  Color softFor(Brightness brightness) => colorFor(brightness)
      .withValues(alpha: brightness == Brightness.dark ? 0.20 : 0.12);
}

const List<ExpenseCategory> expenseCategories = <ExpenseCategory>[
  ExpenseCategory(
    id: 'food',
    label: 'الطعام',
    icon: Icons.restaurant_rounded,
    lightColor: Color(0xFFB84327),
    darkColor: Color(0xFFFF9A7D),
  ),
  ExpenseCategory(
    id: 'transport',
    label: 'المواصلات',
    icon: Icons.directions_bus_rounded,
    lightColor: Color(0xFF2F6091),
    darkColor: Color(0xFF8ABDEE),
  ),
  ExpenseCategory(
    id: 'home',
    label: 'المنزل',
    icon: Icons.home_rounded,
    lightColor: Color(0xFF8A5A16),
    darkColor: Color(0xFFE8B766),
  ),
  ExpenseCategory(
    id: 'health',
    label: 'الصحة',
    icon: Icons.medical_services_rounded,
    lightColor: Color(0xFF1B7259),
    darkColor: Color(0xFF72D9B7),
  ),
  ExpenseCategory(
    id: 'entertainment',
    label: 'الترفيه',
    icon: Icons.sports_esports_rounded,
    lightColor: Color(0xFF6A4A9A),
    darkColor: Color(0xFFC2A5F2),
  ),
  ExpenseCategory(
    id: 'shopping',
    label: 'التسوق',
    icon: Icons.shopping_bag_rounded,
    lightColor: Color(0xFF9B3C6C),
    darkColor: Color(0xFFF29BC4),
  ),
  ExpenseCategory(
    id: 'bills',
    label: 'الفواتير',
    icon: Icons.receipt_long_rounded,
    lightColor: Color(0xFF4D5B66),
    darkColor: Color(0xFFB2C1CC),
  ),
  ExpenseCategory(
    id: 'other',
    label: 'أخرى',
    icon: Icons.more_horiz_rounded,
    lightColor: Color(0xFF6B6555),
    darkColor: Color(0xFFD2C9B4),
  ),
];

ExpenseCategory categoryById(String id) {
  for (final category in expenseCategories) {
    if (category.id == id) return category;
  }
  return expenseCategories.last;
}

class Expense {
  const Expense({
    required this.id,
    required this.amount,
    required this.categoryId,
    required this.note,
    required this.date,
  });

  final String id;
  final double amount;
  final String categoryId;
  final String note;
  final DateTime date;

  ExpenseCategory get category => categoryById(categoryId);

  Expense copyWith({
    double? amount,
    String? categoryId,
    String? note,
    DateTime? date,
  }) {
    return Expense(
      id: id,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      date: date ?? this.date,
    );
  }
}

DateTime dayKey(DateTime date) => DateTime(date.year, date.month, date.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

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

String weekdayName(DateTime date) => _weekdays[date.weekday - 1];

String monthName(DateTime date) => _months[date.month - 1];

String formatFullDate(DateTime date) =>
    '${weekdayName(date)}، ${toArabicDigits(date.day)} ${monthName(date)}';

String formatTime(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour < 12 ? 'ص' : 'م';
  return '${toArabicDigits('$hour:$minute')} $period';
}

String formatDayLabel(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final today = dayKey(reference);
  final yesterday =
      DateTime(reference.year, reference.month, reference.day - 1);
  final target = dayKey(date);
  final base = '${toArabicDigits(date.day)} ${monthName(date)}';
  final yearSuffix =
      date.year == reference.year ? '' : ' ${toArabicDigits(date.year)}';
  if (target == today) return 'اليوم، $base$yearSuffix';
  if (target == yesterday) return 'أمس، $base$yearSuffix';
  return '$base$yearSuffix';
}

String formatShortDate(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final today = dayKey(reference);
  final yesterday =
      DateTime(reference.year, reference.month, reference.day - 1);
  final target = dayKey(date);
  if (target == today) return 'اليوم';
  if (target == yesterday) return 'أمس';
  final yearSuffix =
      date.year == reference.year ? '' : ' ${toArabicDigits(date.year)}';
  return '${toArabicDigits(date.day)} ${monthName(date)}$yearSuffix';
}

String operationsLabel(int count) {
  if (count == 0) return 'لا عمليات';
  if (count == 1) return 'عملية واحدة';
  if (count == 2) return 'عمليتان';
  if (count <= 10) return '${toArabicDigits(count)} عمليات';
  return '${toArabicDigits(count)} عملية';
}

String shortOperationsLabel(int count) {
  if (count == 0) return 'لا عمليات';
  if (count == 1) return 'عملية واحدة';
  if (count == 2) return 'عمليتان';
  if (count <= 10) return '${toArabicDigits(count)} عمليات';
  return '${toArabicDigits(count)} عملية';
}

class DailySpend {
  const DailySpend({required this.day, required this.total});

  final DateTime day;
  final double total;
}
