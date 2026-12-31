import 'package:flutter/material.dart';

import '../app_state.dart';
import '../formatters.dart';
import '../models.dart';
import '../widgets.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({
    super.key,
    required this.state,
    required this.onOpenProducts,
  });

  final AppState state;
  final VoidCallback onOpenProducts;

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {});
  }

  List<Widget> _buildHistory(
    BuildContext context,
    Map<String, List<Sale>> groups,
    DateTime now,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final widgets = <Widget>[];
    for (final entry in groups.entries) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  dayLabel(entry.value.first.soldAt, now),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                salesCountLabel(entry.value.length),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
      for (final sale in entry.value) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SaleTile(state: widget.state, sale: sale),
          ),
        );
      }
      widgets.add(const SizedBox(height: 6));
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sales = state.sales;
    final query = _searchController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? sales
        : sales
              .where((sale) => sale.productName.toLowerCase().contains(query))
              .toList();
    final groups = <String, List<Sale>>{};
    for (final sale in filtered) {
      groups.putIfAbsent(dayKey(sale.soldAt), () => <Sale>[]).add(sale);
    }
    final now = DateTime.now();

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('المبيعات')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverList.list(
              children: <Widget>[
                if (sales.isNotEmpty) ...<Widget>[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.bar_chart_rounded,
                              color: scheme.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'ملخص السجل',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 24,
                          runSpacing: 12,
                          children: <Widget>[
                            _InlineStat(
                              label: 'الإيراد الكلي',
                              value: money(state.totalRevenue),
                            ),
                            _InlineStat(
                              label: 'العمليات',
                              value: formatCount(sales.length),
                            ),
                            _InlineStat(
                              label: 'القطع المباعة',
                              value: formatCount(state.totalItemsSold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => openSaleFlow(
                        context,
                        state,
                        onNeedProducts: widget.onOpenProducts,
                      ),
                      icon: const Icon(Icons.point_of_sale_outlined),
                      label: const Text('تسجيل بيع'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم المنتج',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'مسح البحث',
                              onPressed: _clearSearch,
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ] else
                  const SizedBox(height: 4),
                if (sales.isEmpty)
                  AppCard(
                    child: EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'لا توجد مبيعات بعد',
                      message: 'سجّل أول عملية بيع وسيُخصم المخزون تلقائياً وتظهر العملية هنا.',
                      actionLabel: 'تسجيل أول بيع',
                      filledAction: true,
                      onAction: () => openSaleFlow(
                        context,
                        state,
                        onNeedProducts: widget.onOpenProducts,
                      ),
                    ),
                  )
                else if (filtered.isEmpty)
                  AppCard(
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'لا توجد نتائج',
                      message: 'لم نعثر على عملية بيع بهذا الاسم.',
                      actionLabel: 'مسح البحث',
                      onAction: _clearSearch,
                    ),
                  )
                else
                  ..._buildHistory(context, groups, now),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineStat extends StatelessWidget {
  const _InlineStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _SaleTile extends StatelessWidget {
  const _SaleTile({required this.state, required this.sale});

  final AppState state;
  final Sale sale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ProductAvatar(emoji: sale.emoji, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    sale.productName,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${formatCount(sale.quantity)} × ${money(sale.unitPrice)} • ${formatTime(sale.soldAt)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    money(sale.total),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'خيارات العملية',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (_) => voidSaleFlow(context, state, sale),
              itemBuilder: (menuContext) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'void',
                  height: 52,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.undo_rounded, size: 20, color: scheme.error),
                      const SizedBox(width: 12),
                      Text(
                        'إلغاء البيع',
                        style: TextStyle(
                          color: scheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
