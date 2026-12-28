import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'admin_widgets.dart';

class AdminTransfersPage extends StatefulWidget {
  final AppState state;

  const AdminTransfersPage({super.key, required this.state});

  @override
  State<AdminTransfersPage> createState() => _AdminTransfersPageState();
}

class _AdminTransfersPageState extends State<AdminTransfersPage> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
  }

  void _clearSearch() {
    _search.clear();
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    setState(() => _query = '');
  }

  bool _matches(WalletTransaction tx, String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final List<String> fields = [
      tx.reference,
      tx.fromName ?? '',
      tx.fromAccount ?? '',
      tx.toName ?? '',
      tx.toAccount ?? '',
      tx.note ?? '',
    ];
    for (final String field in fields) {
      if (field.toLowerCase().contains(q)) return true;
    }
    final String digits = normalizeDigits(q).replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isNotEmpty) {
      final String fromAccount = normalizeDigits(tx.fromAccount ?? '');
      final String toAccount = normalizeDigits(tx.toAccount ?? '');
      if (fromAccount.contains(digits) || toAccount.contains(digits)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<WalletTransaction> all = widget.state.adminTransactions
        .where((tx) => tx.type == TxType.transfer)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final List<WalletTransaction> transfers = all.where((tx) => _matches(tx, _query)).toList();
    final bool searching = _query.trim().isNotEmpty;
    final int totalVolume = all.fold(0, (sum, tx) => sum + tx.amount);
    final int shownVolume = transfers.fold(0, (sum, tx) => sum + tx.amount);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AdminPageHeader(
              title: 'التحويلات',
              subtitle: 'استعرض جميع التحويلات بين المستخدمين وابحث بالمرجع أو اسم الطرفين أو رقم الحساب أو الملاحظة.',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _search,
                onChanged: _onQueryChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'ابحث بالمرجع، الاسم، رقم الحساب، أو الملاحظة',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'مسح البحث',
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SodaCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: _SummaryStat(
                        label: 'عدد التحويلات',
                        value: '${transfers.length}',
                        caption: searching ? 'من أصل ${all.length} تحويل' : 'تحويل مسجل',
                        icon: Icons.swap_horiz_rounded,
                        tone: PillTone.info,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 58,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: scheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                    Expanded(
                      child: _SummaryStat(
                        label: 'حجم التحويلات',
                        value: '${formatSdg(shownVolume)} SDG',
                        caption: searching
                            ? 'لنتائج البحث (الإجمالي ${formatSdg(totalVolume)} SDG)'
                            : 'إجمالي الحجم',
                        icon: Icons.payments_outlined,
                        tone: PillTone.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: transfers.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: searching
                            ? EmptyState(
                                icon: Icons.search_off_rounded,
                                title: 'لا توجد تحويلات مطابقة',
                                message: 'لم نجد تحويلاً يطابق "$_query". جرّب مرجعاً أو اسم مستخدم أو رقم حساب آخر.',
                                actionLabel: 'مسح البحث',
                                onAction: _clearSearch,
                              )
                            : const EmptyState(
                                icon: Icons.swap_horiz_rounded,
                                title: 'لا توجد تحويلات بعد',
                                message: 'عندما يحوّل المستخدمون الأموال بين الحسابات ستظهر العمليات هنا مع تفاصيل الطرفين.',
                              ),
                      ),
                    )
                  : ListView.builder(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      itemCount: transfers.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TransferCard(tx: transfers[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final PillTone tone;

  const _SummaryStat({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final ToneColors colors = toneColors(context, tone);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 27,
              height: 27,
              decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(9)),
              child: Icon(icon, size: 16, color: colors.foreground),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.texts.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            style: context.texts.titleLarge?.copyWith(fontWeight: FontWeight.w900, fontSize: 20, height: 1.2),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.texts.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontSize: 11,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _TransferCard extends StatelessWidget {
  final WalletTransaction tx;

  const _TransferCard({required this.tx});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final String note = (tx.note ?? '').trim();
    final String fromName = (tx.fromName ?? '').trim();
    final String toName = (tx.toName ?? '').trim();
    return SodaCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: context.infoContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.swap_horiz_rounded, color: context.onInfoContainer, size: 22),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تحويل • ${tx.reference}',
                      style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.4),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatDateTime(tx.createdAt),
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.payments_outlined, size: 16, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Text(
                'المبلغ المحوّل',
                style: context.texts.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    '${formatSdg(tx.amount)} SDG',
                    style: context.texts.titleMedium?.copyWith(fontWeight: FontWeight.w900, fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TransferParty(
                  label: 'المُرسِل',
                  name: fromName.isEmpty ? 'غير متوفر' : fromName,
                  account: tx.fromAccount,
                  icon: Icons.north_east_rounded,
                  tone: PillTone.warning,
                ),
                const Divider(height: 20),
                _TransferParty(
                  label: 'المُستلِم',
                  name: toName.isEmpty ? 'غير متوفر' : toName,
                  account: tx.toAccount,
                  icon: Icons.south_west_rounded,
                  tone: PillTone.success,
                ),
              ],
            ),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(Icons.sticky_note_2_outlined, size: 16, color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ملاحظة التحويل',
                          style: context.texts.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          note,
                          style: context.texts.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TransferParty extends StatelessWidget {
  final String label;
  final String name;
  final String? account;
  final IconData icon;
  final PillTone tone;

  const _TransferParty({
    required this.label,
    required this.name,
    required this.account,
    required this.icon,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final ToneColors colors = toneColors(context, tone);
    final String accountText = (account ?? '').trim();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, size: 18, color: colors.foreground),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.texts.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                name,
                style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              if (accountText.isNotEmpty) ...[
                const SizedBox(height: 1),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    accountText,
                    textDirection: TextDirection.ltr,
                    style: context.texts.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      fontSize: 11.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
