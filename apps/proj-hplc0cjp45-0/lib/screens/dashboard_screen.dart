import 'package:flutter/material.dart';

import '../app_state.dart';
import '../formatters.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.state,
    required this.onOpenProducts,
    required this.onOpenSales,
  });

  final AppState state;
  final VoidCallback onOpenProducts;
  final VoidCallback onOpenSales;

  String _greeting(int hour) {
    if (hour < 12) return 'صباح الخير';
    if (hour < 17) return 'نهارك سعيد';
    return 'مساء الخير';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final todaySales = state.todaySales;
    final todayItems = todaySales.fold<int>(
      0,
      (sum, sale) => sum + sale.quantity,
    );
    final attention = state.attentionProducts.take(3).toList();
    final recent = state.sales.take(4).toList();
    final stackActions = MediaQuery.textScalerOf(context).scale(15) > 19.5;
    final saleButton = FilledButton.icon(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      onPressed: () =>
          openSaleFlow(context, state, onNeedProducts: onOpenProducts),
      icon: const Icon(Icons.point_of_sale_outlined, size: 20),
      label: const Text('بيع جديد'),
    );
    final productButton = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      onPressed: () => openProductFormFlow(context, state),
      icon: const Icon(Icons.add_box_outlined, size: 20),
      label: const Text('منتج جديد'),
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('دكان بلس')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverList.list(
              children: <Widget>[
                Text(
                  _greeting(now.hour),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatFullDate(now),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  color: scheme.primaryContainer,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.trending_up_rounded,
                              color: scheme.onPrimary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'مبيعات اليوم',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          money(
                            todaySales.fold<double>(
                              0,
                              (sum, sale) => sum + sale.total,
                            ),
                          ),
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          InfoPill(
                            icon: Icons.receipt_long_outlined,
                            label: salesCountLabel(todaySales.length),
                          ),
                          InfoPill(
                            icon: Icons.shopping_bag_outlined,
                            label: '${formatCount(todayItems)} قطعة مباعة',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (stackActions) ...<Widget>[
                  SizedBox(width: double.infinity, child: saleButton),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, child: productButton),
                ] else
                  Row(
                    children: <Widget>[
                      Expanded(child: saleButton),
                      const SizedBox(width: 8),
                      Expanded(child: productButton),
                    ],
                  ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'تنبيهات المخزون',
                  actionLabel: 'كل المنتجات',
                  onAction: onOpenProducts,
                ),
                const SizedBox(height: 8),
                if (attention.isEmpty)
                  const _StockHealthyCard()
                else
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        for (var i = 0; i < attention.length; i++) ...<Widget>[
                          _AttentionRow(
                            product: attention[i],
                            onRestock: () =>
                                openRestockFlow(context, state, attention[i]),
                          ),
                          if (i != attention.length - 1)
                            const Divider(indent: 14, endIndent: 14),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'آخر العمليات',
                  actionLabel: recent.isEmpty ? null : 'عرض الكل',
                  onAction: onOpenSales,
                ),
                const SizedBox(height: 8),
                if (recent.isEmpty)
                  AppCard(
                    child: EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'لا توجد مبيعات بعد',
                      message: 'سجّل أول عملية بيع من زر بيع جديد، وسيظهر أثرها هنا وفي المخزون.',
                    ),
                  )
                else
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        for (var i = 0; i < recent.length; i++) ...<Widget>[
                          _RecentSaleRow(sale: recent[i]),
                          if (i != recent.length - 1)
                            const Divider(indent: 14, endIndent: 14),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StockHealthyCard extends StatelessWidget {
  const _StockHealthyCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = successTone(context);
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tone.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.check_circle_outline_rounded,
              color: tone.foreground,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('المخزون بحالة جيدة', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'لا توجد منتجات منخفضة أو نافدة تحتاج إلى تعبئة الآن.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({required this.product, required this.onRestock});

  final Product product;
  final VoidCallback onRestock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onRestock,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ProductAvatar(emoji: product.emoji, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    product.name,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  StockBadge(product: product),
                ],
              ),
            ),
            const SizedBox(width: 4),
            TextButton(onPressed: onRestock, child: const Text('تعبئة')),
          ],
        ),
      ),
    );
  }
}

class _RecentSaleRow extends StatelessWidget {
  const _RecentSaleRow({required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ProductAvatar(emoji: sale.emoji, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  sale.productName,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${formatCount(sale.quantity)} × ${money(sale.unitPrice)} • ${formatTime(sale.soldAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            money(sale.total),
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
