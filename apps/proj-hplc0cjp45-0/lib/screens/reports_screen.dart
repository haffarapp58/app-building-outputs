import 'package:flutter/material.dart';

import '../app_state.dart';
import '../formatters.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

enum _ReportPeriod { today, week, month }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.state,
    required this.onOpenProducts,
  });

  final AppState state;
  final VoidCallback onOpenProducts;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportPeriodData {
  _ReportPeriodData({required this.name, required this.emoji});

  final String name;
  final String emoji;
  int quantity = 0;
  double revenue = 0;
}

class _ReportsScreenState extends State<ReportsScreen> {
  _ReportPeriod _period = _ReportPeriod.week;

  DateTime _startFor(_ReportPeriod period, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (period) {
      _ReportPeriod.today => today,
      _ReportPeriod.week => today.subtract(const Duration(days: 6)),
      _ReportPeriod.month => today.subtract(const Duration(days: 29)),
    };
  }

  String _captionFor(_ReportPeriod period) {
    return switch (period) {
      _ReportPeriod.today => 'اليوم',
      _ReportPeriod.week => 'آخر 7 أيام',
      _ReportPeriod.month => 'آخر 30 يوماً',
    };
  }

  List<_ReportPeriodData> _topProducts(List<Sale> sales) {
    final byProduct = <String, _ReportPeriodData>{};
    for (final sale in sales) {
      final item = byProduct.putIfAbsent(
        sale.productId,
        () => _ReportPeriodData(name: sale.productName, emoji: sale.emoji),
      );
      item.quantity += sale.quantity;
      item.revenue += sale.total;
    }
    final items = byProduct.values.toList()
      ..sort((a, b) {
        final byQuantity = b.quantity.compareTo(a.quantity);
        if (byQuantity != 0) return byQuantity;
        return b.revenue.compareTo(a.revenue);
      });
    return items.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final start = _startFor(_period, now);
    final periodSales = state.sales
        .where((sale) => !sale.soldAt.isBefore(start))
        .toList();
    final revenue = periodSales.fold<double>(
      0,
      (sum, sale) => sum + sale.total,
    );
    final itemsSold = periodSales.fold<int>(
      0,
      (sum, sale) => sum + sale.quantity,
    );
    final averageSale = periodSales.isEmpty
        ? 0.0
        : revenue / periodSales.length;
    final topProducts = _topProducts(periodSales);
    final caption = _captionFor(_period);

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('التقارير')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverList.list(
              children: <Widget>[
                SegmentedButton<_ReportPeriod>(
                  segments: const <ButtonSegment<_ReportPeriod>>[
                    ButtonSegment<_ReportPeriod>(
                      value: _ReportPeriod.today,
                      label: Text('اليوم'),
                    ),
                    ButtonSegment<_ReportPeriod>(
                      value: _ReportPeriod.week,
                      label: Text('الأسبوع'),
                    ),
                    ButtonSegment<_ReportPeriod>(
                      value: _ReportPeriod.month,
                      label: Text('الشهر'),
                    ),
                  ],
                  selected: <_ReportPeriod>{_period},
                  showSelectedIcon: false,
                  expandedInsets: EdgeInsets.zero,
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      setState(() => _period = selection.first);
                    }
                  },
                  style: ButtonStyle(
                    padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
                      EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    ),
                    textStyle: WidgetStatePropertyAll<TextStyle?>(
                      theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
                              Icons.insights_rounded,
                              color: scheme.onPrimary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'إجمالي الإيرادات',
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
                          money(revenue),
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
                            icon: Icons.calendar_today_outlined,
                            label: caption,
                          ),
                          InfoPill(
                            icon: Icons.receipt_long_outlined,
                            label: salesCountLabel(periodSales.length),
                          ),
                          InfoPill(
                            icon: Icons.shopping_bag_outlined,
                            label: '${formatCount(itemsSold)} قطعة',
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
                const SizedBox(height: 16),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.receipt_long_outlined,
                          label: 'متوسط قيمة البيع',
                          value: money(averageSale),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.warehouse_outlined,
                          label: 'قيمة المخزون',
                          value: money(state.inventoryValue),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'الأكثر مبيعاً'),
                const SizedBox(height: 8),
                if (topProducts.isEmpty)
                  AppCard(
                    child: EmptyState(
                      icon: Icons.query_stats_rounded,
                      title: 'لا توجد مبيعات في هذه الفترة',
                      message: 'جرّب فترة أوسع أو سجّل عملية بيع جديدة لتظهر المنتجات الأكثر مبيعاً هنا.',
                      actionLabel: _period == _ReportPeriod.month
                          ? null
                          : 'عرض الشهر',
                      onAction: _period == _ReportPeriod.month
                          ? null
                          : () => setState(() => _period = _ReportPeriod.month),
                    ),
                  )
                else
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        for (
                          var i = 0;
                          i < topProducts.length;
                          i++
                        ) ...<Widget>[
                          _TopProductRow(
                            rank: i + 1,
                            item: topProducts[i],
                            maxQuantity: topProducts.first.quantity,
                          ),
                          if (i != topProducts.length - 1)
                            const Divider(height: 24),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'صحة المخزون',
                  actionLabel: 'إدارة المخزون',
                  onAction: widget.onOpenProducts,
                ),
                const SizedBox(height: 8),
                _StockHealthCard(state: state),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, size: 20, color: scheme.primary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopProductRow extends StatelessWidget {
  const _TopProductRow({
    required this.rank,
    required this.item,
    required this.maxQuantity,
  });

  final int rank;
  final _ReportPeriodData item;
  final int maxQuantity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = maxQuantity <= 0
        ? 0.0
        : (item.quantity / maxQuantity).clamp(0.0, 1.0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: rank == 1 ? scheme.primary : scheme.secondaryContainer,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$rank',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: rank == 1 ? scheme.onPrimary : scheme.onSecondaryContainer,
            ),
          ),
        ),
        const SizedBox(width: 8),
        ProductAvatar(emoji: item.emoji, size: 40),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                item.name,
                style: theme.textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${formatCount(item.quantity)} قطعة • ${money(item.revenue)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: rank == 1 ? scheme.primary : scheme.secondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StockHealthCard extends StatelessWidget {
  const _StockHealthCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final low = state.lowStockCount;
    final out = state.outOfStockCount;
    if (low == 0 && out == 0) {
      final tone = successTone(context);
      final theme = Theme.of(context);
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
                  Text(
                    'المخزون في وضع جيد',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'لا توجد منتجات منخفضة أو نافدة تحتاج إلى متابعة.',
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
    return AppCard(
      child: Column(
        children: <Widget>[
          _HealthRow(
            icon: Icons.warning_amber_rounded,
            tone: warningTone(context),
            title: 'مخزون منخفض',
            subtitle: 'منتجات تحتاج إعادة تعبئة',
            count: low,
          ),
          const Divider(height: 24),
          _HealthRow(
            icon: Icons.error_outline_rounded,
            tone: dangerTone(context),
            title: 'نفد المخزون',
            subtitle: 'منتجات غير متاحة للبيع',
            count: out,
          ),
        ],
      ),
    );
  }
}

class _HealthRow extends StatelessWidget {
  const _HealthRow({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.count,
  });

  final IconData icon;
  final ToneColors tone;
  final String title;
  final String subtitle;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: tone.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 22, color: tone.foreground),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          formatCount(count),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: count > 0 ? tone.foreground : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
