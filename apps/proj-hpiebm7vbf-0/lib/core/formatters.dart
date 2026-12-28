import 'models.dart';

String _groupDigits(int value) {
  final raw = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    final remaining = raw.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write(',');
    buffer.write(raw[i]);
  }
  return buffer.toString();
}

String formatSdg(int amount) {
  final sign = amount < 0 ? '-' : '';
  return '$sign${_groupDigits(amount.abs())}';
}

String formatSdgWithCurrency(int amount) => '${formatSdg(amount)} SDG';

String formatSdgSigned(int amount) {
  final sign = amount >= 0 ? '+' : '-';
  return '$sign${_groupDigits(amount.abs())} SDG';
}

String formatSdgSignedBare(int amount) {
  final sign = amount >= 0 ? '+' : '-';
  return '$sign${_groupDigits(amount.abs())}';
}

const _arabicMonths = <String>[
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

String formatDate(DateTime date) {
  final d = date.toLocal();
  return '${d.day} ${_arabicMonths[d.month - 1]} ${d.year}';
}

String formatTime(DateTime date) {
  final d = date.toLocal();
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final period = d.hour >= 12 ? 'م' : 'ص';
  return '$hour:$minute $period';
}

String formatDateTime(DateTime date) => '${formatDate(date)} • ${formatTime(date)}';

String formatShortDateTime(DateTime date) =>
    '${formatDate(date)} • ${formatTime(date)}';

String normalizeDigits(String input) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final ch = String.fromCharCode(rune);
    final ai = arabic.indexOf(ch);
    final pi = persian.indexOf(ch);
    if (ai >= 0) {
      buffer.write(ai);
    } else if (pi >= 0) {
      buffer.write(pi);
    } else {
      buffer.write(ch);
    }
  }
  return buffer.toString();
}

/// Returns a positive whole SDG amount or null when the input is invalid.
int? parseSdgInput(String raw) {
  final normalized = normalizeDigits(raw)
      .replaceAll(',', '')
      .replaceAll('٬', '')
      .replaceAll(' ', '')
      .trim();
  if (normalized.isEmpty) return null;
  if (!RegExp(r'^\d+$').hasMatch(normalized)) return null;
  final value = int.tryParse(normalized);
  if (value == null || value <= 0) return null;
  return value;
}

String initialsOf(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '؟';
  if (parts.length == 1) return parts.first.substring(0, 1);
  return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}';
}

String methodLabel(String method) => method;

String txTypeLabel(TxType type) {
  switch (type) {
    case TxType.welcomeBonus:
      return 'مكافأة ترحيب';
    case TxType.deposit:
      return 'إيداع';
    case TxType.transfer:
      return 'تحويل';
    case TxType.withdrawal:
      return 'سحب';
    case TxType.adjustmentCredit:
      return 'إيداع إداري';
    case TxType.adjustmentDebit:
      return 'خصم إداري';
    case TxType.adjustmentReset:
      return 'تصفير رصيد';
  }
}

String txTitleFor(WalletTransaction tx, String account) {
  switch (tx.type) {
    case TxType.welcomeBonus:
      return 'مكافأة الترحيب';
    case TxType.deposit:
      return 'إيداع معتمد';
    case TxType.transfer:
      return tx.isIncomingFor(account)
          ? 'تحويل وارد من ${tx.fromName ?? 'مستخدم'}'
          : 'تحويل صادر إلى ${tx.toName ?? 'مستخدم'}';
    case TxType.withdrawal:
      return 'سحب من المحفظة';
    case TxType.adjustmentCredit:
      return 'إيداع إداري';
    case TxType.adjustmentDebit:
      return 'خصم إداري';
    case TxType.adjustmentReset:
      return 'تصفير الرصيد';
  }
}

String txSubtitleFor(WalletTransaction tx, String account) {
  switch (tx.type) {
    case TxType.welcomeBonus:
      return 'مكافأة لمرة واحدة';
    case TxType.deposit:
      return 'بعد التحقق من وصول الأموال';
    case TxType.transfer:
      final other = tx.isIncomingFor(account)
          ? 'من ${tx.fromAccount ?? ''}'
          : 'إلى ${tx.toAccount ?? ''}';
      return other;
    case TxType.withdrawal:
      return tx.note ?? 'طلب سحب معتمد';
    case TxType.adjustmentCredit:
    case TxType.adjustmentDebit:
    case TxType.adjustmentReset:
      return tx.note ?? 'تسوية إدارية';
  }
}
