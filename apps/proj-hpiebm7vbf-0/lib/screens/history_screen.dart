import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'receipt_screen.dart';
import 'transfer_screen.dart';

enum _HistoryFilter { all, incoming, outgoing }

class HistoryScreen extends StatefulWidget {
  final AppState state;

  const HistoryScreen({super.key, required this.state});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _search = TextEditingController();
  _HistoryFilter _filter = _HistoryFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    FocusScope.of(context).unfocus();
    _search.clear();
    setState(() => _filter = _HistoryFilter.all);
  }

  void _openReceipt(WalletTransaction tx) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptScreen(state: widget.state, tx: tx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final User? user = widget.state.user;
    if (user == null) return const SizedBox.shrink();
    final List<WalletTransaction> all = widget.state.transactions;
    final String query = _search.text.trim().toLowerCase();
    final String normalizedQuery = normalizeDigits(query);

    final List<WalletTransaction> filtered = all.where((tx) {
      final bool matchesQuery = query.isEmpty ||
          tx.reference.toLowerCase().contains(query) ||
          tx.reference.toLowerCase().contains(normalizedQuery);
      if (!matchesQuery) return false;
      final bool incoming = tx.isIncomingFor(user.accountNumber);
      switch (_filter) {
        case _HistoryFilter.all:
          return true;
        case _HistoryFilter.incoming:
          return incoming;
        case _HistoryFilter.outgoing:
          return !incoming;
      }
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          floating: true,
          title: const Text('سجل العمليات'),
          actions: [
            IconButton(
              tooltip: 'تحديث',
              onPressed: widget.state.refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'البحث برقم العملية',
                        hintText: 'مثال: SB-100012',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'مسح البحث',
                                onPressed: _clear,
                                icon: const Icon(Icons.close_rounded),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChip(
                          label: 'الكل',
                          selected: _filter == _HistoryFilter.all,
                          onSelected: () => setState(() => _filter = _HistoryFilter.all),
                        ),
                        _FilterChip(
                          label: 'عمليات واردة',
                          selected: _filter == _HistoryFilter.incoming,
                          onSelected: () => setState(() => _filter = _HistoryFilter.incoming),
                        ),
                        _FilterChip(
                          label: 'عمليات صادرة',
                          selected: _filter == _HistoryFilter.outgoing,
                          onSelected: () => setState(() => _filter = _HistoryFilter.outgoing),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (all.isEmpty)
                      EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'سجل العمليات فارغ',
                        message: 'ابدأ أول تحويل أو اطلب إيداعاً لتظهر عملياتك هنا مع إيصال معتمد لكل عملية.',
                        actionLabel: 'إجراء تحويل',
                        onAction: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => TransferScreen(state: widget.state),
                            ),
                          );
                        },
                      )
                    else if (filtered.isEmpty)
                      EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'لا توجد عمليات مطابقة',
                        message: 'تأكد من رقم العملية أو غيّر عامل التصفية. يمكنك أيضاً مسح البحث لعرض كل العمليات.',
                        actionLabel: 'مسح البحث والتصفية',
                        onAction: _clear,
                      )
                    else ...[
                      Row(
                        children: [
                          Icon(Icons.format_list_bulleted_rounded, size: 18, color: scheme.onSurfaceVariant),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              query.isEmpty
                                  ? '${filtered.length} عملية'
                                  : 'نتائج البحث عن "$query": ${filtered.length} عملية',
                              style: context.texts.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      for (final WalletTransaction tx in filtered) ...[
                        SodaCard(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                          onTap: () => _openReceipt(tx),
                          child: TransactionTile(
                            tx: tx,
                            account: user.accountNumber,
                            onTap: () => _openReceipt(tx),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      labelStyle: TextStyle(
        color: selected ? scheme.onSecondaryContainer : scheme.onSurface,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        fontSize: 13,
      ),
    );
  }
}
