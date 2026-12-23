import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'models.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onAdd,
    required this.onEdit,
    required this.onSeeAll,
    required this.onToggleTheme,
  });

  final ExpenseStore store;
  final VoidCallback onAdd;
  final ValueChanged<Expense> onEdit;
  final VoidCallback onSeeAll;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final recent = store.recent;
    final now = DateTime.now();
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 128;

    return ListView(
      key: const PageStorageKey<String>('home-scroll'),
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
      children: <Widget>[
        AppHeader(
          brand: 'مصاريفي',
          title: formatFullDate(now),
          subtitle: 'نظرة سريعة على يومك المالي.',
          onToggleTheme: onToggleTheme,
        ),
        const SizedBox(height: 20),
        DailyPulseHero(
          spent: store.todayTotal,
          budget: store.dailyBudget,
          count: store.todayCount,
        ),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: MiniStatCard(
                  label: 'آخر ٧ أيام',
                  amount: formatMoney(store.lastSevenDaysTotal),
                  footnote: shortOperationsLabel(store.lastSevenDaysCount),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MiniStatCard(
                  label: 'هذا الشهر',
                  amount: formatMoney(store.monthTotal),
                  footnote: shortOperationsLabel(store.monthCount),
                  highlighted: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SectionHeader(
          title: 'أحدث المصروفات',
          actionLabel: recent.isEmpty ? null : 'عرض السجل',
          onAction: onSeeAll,
        ),
        const SizedBox(height: 6),
        if (recent.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_rounded,
            title: 'لا مصروفات بعد',
            message: 'سجّل أول مصروف اليوم وستظهر الأرقام هنا فورًا.',
            actionLabel: 'أضف أول مصروف',
            onAction: onAdd,
          )
        else
          ExpenseListCard(
            expenses: recent,
            onTap: onEdit,
          ),
      ],
    );
  }
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.store,
    required this.onAdd,
    required this.onEdit,
    required this.onToggleTheme,
  });

  final ExpenseStore store;
  final VoidCallback onAdd;
  final ValueChanged<Expense> onEdit;
  final VoidCallback onToggleTheme;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _categoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Expense> get _filtered {
    final query = normalizeArabic(_query);
    return widget.store.sorted.where((expense) {
      if (_categoryId != null && expense.categoryId != _categoryId) {
        return false;
      }
      if (query.isEmpty) return true;
      final category = expense.category;
      final haystack = normalizeArabic(
        '${expense.note} ${category.label} ${formatMoney(expense.amount)}',
      );
      return haystack.contains(query);
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _categoryId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final hasFilters = _query.trim().isNotEmpty || _categoryId != null;
    final filtered = _filtered;
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 128;

    final groups = <DateTime, List<Expense>>{};
    for (final expense in filtered) {
      groups.putIfAbsent(dayKey(expense.date), () => <Expense>[]).add(expense);
    }

    return ListView(
      key: const PageStorageKey<String>('history-scroll'),
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
      children: <Widget>[
        AppHeader(
          title: 'السجل',
          subtitle: 'كل مصروف، بتفاصيله.',
          onToggleTheme: widget.onToggleTheme,
        ),
        const SizedBox(height: 18),
        Container(
          decoration: panelDecoration(context, radius: 20),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: 'ابحث عن مصروف',
              filled: false,
              isDense: true,
              prefixIcon: Icon(Icons.search_rounded, color: palette.inkMuted),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 48,
              ),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'مسح البحث',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: palette.inkMuted,
                      ),
                    ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 15,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _CategoryFilterRow(
          selectedId: _categoryId,
          onSelected: (id) => setState(() => _categoryId = id),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            '${operationsLabel(filtered.length)}${hasFilters ? ' بعد التصفية' : ''}',
            style: textTheme.labelSmall?.copyWith(color: palette.inkMuted),
          ),
        ),
        const SizedBox(height: 12),
        if (widget.store.expenses.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_rounded,
            title: 'السجل فارغ',
            message: 'ابدأ بتسجيل أول مصروف ليظهر سجلك الكامل هنا.',
            actionLabel: 'أضف أول مصروف',
            onAction: widget.onAdd,
          )
        else if (filtered.isEmpty)
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'لا توجد نتائج',
            message: 'جرّب كلمة أخرى أو اختر فئة مختلفة.',
            actionLabel: 'مسح البحث والتصفية',
            actionIcon: Icons.filter_alt_off_rounded,
            onAction: _clearFilters,
          )
        else
          for (final entry in groups.entries) ...<Widget>[
            _DayHeader(
              label: formatDayLabel(entry.key),
              total: widget.store.totalFor(entry.value),
            ),
            ExpenseListCard(
              expenses: entry.value,
              onTap: widget.onEdit,
              useTime: true,
            ),
          ],
      ],
    );
  }
}

class _CategoryFilterRow extends StatelessWidget {
  const _CategoryFilterRow({
    required this.selectedId,
    required this.onSelected,
  });

  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: <Widget>[
          _FilterPill(
            label: 'الكل',
            selected: selectedId == null,
            onTap: () => onSelected(null),
          ),
          for (final category in expenseCategories) ...<Widget>[
            const SizedBox(width: 8),
            _FilterPill(
              label: category.label,
              selected: selectedId == category.id,
              onTap: () => onSelected(category.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'تصفية حسب $label',
      excludeSemantics: true,
      child: Material(
        color: selected ? palette.primary : palette.surface,
        clipBehavior: Clip.antiAlias,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? palette.primary : palette.divider),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (selected) ...<Widget>[
                    Icon(Icons.check_rounded,
                        size: 16, color: palette.onPrimary),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    label,
                    style: textTheme.labelMedium?.copyWith(
                      color: selected ? palette.onPrimary : palette.ink,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.label, required this.total});

  final String label;
  final double total;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style:
                  textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${formatMoney(total)} ر.س',
            style: textTheme.labelMedium?.copyWith(
              color: palette.inkMuted,
              fontWeight: FontWeight.w700,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.store,
    required this.onAdd,
    required this.onEditBudget,
    required this.onToggleTheme,
  });

  final ExpenseStore store;
  final VoidCallback onAdd;
  final VoidCallback onEditBudget;
  final VoidCallback onToggleTheme;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.month;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final periodExpenses = store.expensesForPeriod(_period);
    final total = store.totalFor(periodExpenses);
    final totals = store.categoryTotals(periodExpenses);
    final counts = store.categoryCounts(periodExpenses);
    final sortedCategories = expenseCategories
        .where((category) => (totals[category.id] ?? 0) > 0)
        .toList()
      ..sort(
        (a, b) => (totals[b.id] ?? 0).compareTo(totals[a.id] ?? 0),
      );
    final activeDays = store.activeDays(periodExpenses);
    final average = total / activeDays;
    final sevenDays = store.lastSevenDays();
    final maxDay = sevenDays.fold<double>(
      0,
      (maximum, day) => day.total > maximum ? day.total : maximum,
    );
    final periodLabel =
        _period == ReportPeriod.month ? 'هذا الشهر' : 'آخر ٧ أيام';
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 128;

    return ListView(
      key: const PageStorageKey<String>('reports-scroll'),
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
      children: <Widget>[
        AppHeader(
          title: 'التقارير',
          subtitle: 'أين يذهب مالك؟',
          onToggleTheme: widget.onToggleTheme,
        ),
        const SizedBox(height: 18),
        _PeriodSwitch(
          period: _period,
          onChanged: (period) => setState(() => _period = period),
        ),
        const SizedBox(height: 16),
        if (periodExpenses.isEmpty)
          EmptyState(
            icon: Icons.insights_rounded,
            title: 'لا بيانات في هذه الفترة',
            message: 'أضف مصروفًا جديدًا لتظهر لك الأرقام والتحليلات هنا.',
            actionLabel: 'أضف مصروفًا',
            onAction: widget.onAdd,
          )
        else ...<Widget>[
          _SummaryCard(
            total: total,
            periodLabel: periodLabel,
            operations: operationsLabel(periodExpenses.length),
            averageLabel: '${formatMoney(average)} ر.س',
          ),
          const SizedBox(height: 14),
          _WeeklyPulseCard(days: sevenDays, maxTotal: maxDay),
          const SizedBox(height: 14),
          _CategoryBreakdownCard(
            categories: sortedCategories,
            totals: totals,
            counts: counts,
            total: total,
          ),
        ],
        const SizedBox(height: 14),
        _BudgetCard(
          budget: store.dailyBudget,
          onEdit: widget.onEditBudget,
        ),
      ],
    );
  }
}

class _PeriodSwitch extends StatelessWidget {
  const _PeriodSwitch({required this.period, required this.onChanged});

  final ReportPeriod period;
  final ValueChanged<ReportPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.divider),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _PeriodSegment(
              label: 'هذا الشهر',
              selected: period == ReportPeriod.month,
              onTap: () => onChanged(ReportPeriod.month),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _PeriodSegment(
              label: 'آخر ٧ أيام',
              selected: period == ReportPeriod.week,
              onTap: () => onChanged(ReportPeriod.week),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodSegment extends StatelessWidget {
  const _PeriodSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? palette.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (selected) ...<Widget>[
                        Icon(
                          Icons.check_circle_rounded,
                          size: 17,
                          color: palette.primary,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        label,
                        style: textTheme.labelLarge?.copyWith(
                          color: selected ? palette.primary : palette.inkMuted,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.periodLabel,
    required this.operations,
    required this.averageLabel,
  });

  final double total;
  final String periodLabel;
  final String operations;
  final String averageLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: panelDecoration(context, radius: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Text(
                  'إجمالي المصروفات',
                  style:
                      textTheme.titleMedium?.copyWith(color: palette.inkMuted),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: palette.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  periodLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: palette.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  formatMoney(total),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -0.8,
                    color: palette.ink,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'ر.س',
                    style: textTheme.labelLarge?.copyWith(
                      color: palette.inkMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: palette.divider),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _SummaryStat(label: 'عدد العمليات', value: operations),
              ),
              Container(
                width: 1,
                height: 42,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: palette.divider,
              ),
              Expanded(
                child: _SummaryStat(
                  label: 'متوسط يوم الإنفاق',
                  value: averageLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: palette.inkMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _WeeklyPulseCard extends StatelessWidget {
  const _WeeklyPulseCard({required this.days, required this.maxTotal});

  final List<DailySpend> days;
  final double maxTotal;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final today = DateTime.now();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: panelDecoration(context, radius: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('إيقاع الأسبوع', style: textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            'آخر ٧ أيام',
            style: textTheme.bodySmall?.copyWith(color: palette.inkMuted),
          ),
          const SizedBox(height: 18),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              children: <Widget>[
                SizedBox(
                  height: 92,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      for (final day in days)
                        Expanded(
                          child: Semantics(
                            label:
                                '${weekdayName(day.day)}، ${formatMoney(day.total)} ريال',
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: 20,
                                height: maxTotal <= 0
                                    ? 4
                                    : math.max(4, 92 * day.total / maxTotal),
                                decoration: BoxDecoration(
                                  color: isSameDay(day.day, today)
                                      ? palette.primary
                                      : palette.primary.withValues(
                                          alpha: isDark ? 0.32 : 0.24,
                                        ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    for (final day in days)
                      Expanded(
                        child: Center(
                          child: Container(
                            padding: isSameDay(day.day, today)
                                ? const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  )
                                : EdgeInsets.zero,
                            decoration: isSameDay(day.day, today)
                                ? BoxDecoration(
                                    color: palette.primarySoft,
                                    borderRadius: BorderRadius.circular(8),
                                  )
                                : null,
                            child: Text(
                              toArabicDigits(day.day.day),
                              style: textTheme.labelSmall?.copyWith(
                                color: isSameDay(day.day, today)
                                    ? palette.primary
                                    : palette.inkMuted,
                                fontWeight: isSameDay(day.day, today)
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (maxTotal > 0) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              'أعلى يوم: ${formatMoney(maxTotal)} ر.س',
              style: textTheme.labelSmall?.copyWith(color: palette.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  const _CategoryBreakdownCard({
    required this.categories,
    required this.totals,
    required this.counts,
    required this.total,
  });

  final List<ExpenseCategory> categories;
  final Map<String, double> totals;
  final Map<String, int> counts;
  final double total;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: panelDecoration(context, radius: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('حسب الفئة', style: textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            'أين ذهب أكبر مبلغ؟',
            style: textTheme.bodySmall?.copyWith(color: palette.inkMuted),
          ),
          const SizedBox(height: 18),
          for (var index = 0; index < categories.length; index++) ...<Widget>[
            _CategoryBreakdownRow(
              category: categories[index],
              amount: totals[categories[index].id] ?? 0,
              count: counts[categories[index].id] ?? 0,
              total: total,
            ),
            if (index != categories.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: palette.divider),
              ),
          ],
        ],
      ),
    );
  }
}

class _CategoryBreakdownRow extends StatelessWidget {
  const _CategoryBreakdownRow({
    required this.category,
    required this.amount,
    required this.count,
    required this.total,
  });

  final ExpenseCategory category;
  final double amount;
  final int count;
  final double total;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final ratio = total <= 0 ? 0.0 : amount / total;
    final percent = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            CategoryBadge(
              category: category,
              size: 40,
              iconSize: 20,
              radius: 13,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          category.label,
                          style: textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              formatMoney(amount),
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFeatures: const <FontFeature>[
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'ر.س',
                              style: textTheme.labelSmall?.copyWith(
                                color: palette.inkMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${shortOperationsLabel(count)}، ${toArabicDigits(percent)}٪ من المصروف',
                    style: textTheme.labelSmall?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 52),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: double.infinity,
              height: 8,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: ColoredBox(color: palette.surfaceAlt),
                  ),
                  FractionallySizedBox(
                    widthFactor: ratio.clamp(0.0, 1.0),
                    alignment: AlignmentDirectional.centerStart,
                    child: SizedBox(
                      height: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: category.colorFor(brightness),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.budget, required this.onEdit});

  final double budget;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: panelDecoration(context, radius: 24),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.savings_outlined,
              color: palette.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('الميزانية اليومية', style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${formatMoney(budget)} ر.س',
                  style: textTheme.labelMedium?.copyWith(
                    color: palette.inkMuted,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: const Text('تعديل'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
