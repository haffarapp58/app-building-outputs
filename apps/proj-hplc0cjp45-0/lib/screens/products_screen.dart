import 'package:flutter/material.dart';

import '../app_state.dart';
import '../formatters.dart';
import '../models.dart';
import '../widgets.dart';

enum _StockFilter { all, inStock, low, out }

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  _StockFilter _filter = _StockFilter.all;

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

  bool _matchesFilter(Product product) {
    return switch (_filter) {
      _StockFilter.all => true,
      _StockFilter.inStock => product.status == StockStatus.inStock,
      _StockFilter.low => product.status == StockStatus.low,
      _StockFilter.out => product.status == StockStatus.out,
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final products = state.products;
    final query = _searchController.text.trim().toLowerCase();
    final filtered = products.where((product) {
      if (!_matchesFilter(product)) return false;
      if (query.isEmpty) return true;
      return product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
    }).toList();

    final inStockCount = products
        .where((product) => product.status == StockStatus.inStock)
        .length;
    final attention = state.attentionCount;
    final summary = products.isEmpty
        ? 'أضف منتجاتك ليبدأ التتبع'
        : attention == 0
        ? 'المنتجات: ${formatCount(products.length)} • المخزون بحالة جيدة'
        : 'المنتجات: ${formatCount(products.length)} • تحتاج انتباه: ${formatCount(attention)}';

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('المنتجات')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverList.list(
              children: <Widget>[
                Text(
                  summary,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (products.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'ابحث في المنتجات',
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
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        _FilterChip(
                          label: 'الكل (${formatCount(products.length)})',
                          selected: _filter == _StockFilter.all,
                          onTap: () =>
                              setState(() => _filter = _StockFilter.all),
                        ),
                        _FilterChip(
                          label: 'متوفر (${formatCount(inStockCount)})',
                          selected: _filter == _StockFilter.inStock,
                          onTap: () =>
                              setState(() => _filter = _StockFilter.inStock),
                        ),
                        _FilterChip(
                          label: 'منخفض (${formatCount(state.lowStockCount)})',
                          selected: _filter == _StockFilter.low,
                          onTap: () =>
                              setState(() => _filter = _StockFilter.low),
                        ),
                        _FilterChip(
                          label: 'نفد (${formatCount(state.outOfStockCount)})',
                          selected: _filter == _StockFilter.out,
                          onTap: () =>
                              setState(() => _filter = _StockFilter.out),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => openProductFormFlow(context, state),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('إضافة منتج'),
                    ),
                  ),
                  const SizedBox(height: 12),
                ] else
                  const SizedBox(height: 12),
                if (products.isEmpty)
                  AppCard(
                    child: EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'رفّ المنتجات فارغ',
                      message: 'أضف أول منتج ليبدأ الدكان بتتبع المخزون والمبيعات تلقائياً.',
                      actionLabel: 'إضافة منتج',
                      filledAction: true,
                      onAction: () => openProductFormFlow(context, state),
                    ),
                  )
                else if (filtered.isEmpty)
                  AppCard(
                    child: EmptyState(
                      icon: query.isEmpty
                          ? Icons.inventory_2_outlined
                          : Icons.search_off_rounded,
                      title: query.isEmpty
                          ? 'لا توجد منتجات هنا'
                          : 'لا توجد نتائج',
                      message: query.isEmpty
                          ? 'غيّر حالة المخزون لعرض منتجات أخرى.'
                          : 'لم نعثر على منتج بهذا الاسم. جرّب اسماً آخر أو امسح البحث.',
                      actionLabel: query.isEmpty ? 'عرض الكل' : 'مسح البحث',
                      onAction: query.isEmpty
                          ? () => setState(() => _filter = _StockFilter.all)
                          : _clearSearch,
                    ),
                  )
                else
                  for (final product in filtered)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ProductCard(state: state, product: product),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: scheme.secondaryContainer,
        side: BorderSide(
          color: selected ? Colors.transparent : scheme.outlineVariant,
        ),
        labelStyle: theme.textTheme.labelLarge?.copyWith(
          color: selected
              ? scheme.onSecondaryContainer
              : scheme.onSurfaceVariant,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.state, required this.product});

  final AppState state;
  final Product product;

  void _handleAction(BuildContext context, String action) {
    switch (action) {
      case 'restock':
        openRestockFlow(context, state, product);
      case 'edit':
        openProductFormFlow(context, state, product: product);
      case 'delete':
        deleteProductFlow(context, state, product);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => openProductFormFlow(context, state, product: product),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ProductAvatar(emoji: product.emoji, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(product.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${product.category} • ${money(product.price)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StockBadge(product: product),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'خيارات المنتج',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (action) => _handleAction(context, action),
              itemBuilder: (menuContext) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'restock',
                  height: 52,
                  child: _MenuRow(
                    icon: Icons.add_box_outlined,
                    label: 'إعادة تعبئة',
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'edit',
                  height: 52,
                  child: _MenuRow(icon: Icons.edit_outlined, label: 'تعديل'),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  height: 52,
                  child: _MenuRow(
                    icon: Icons.delete_outline_rounded,
                    label: 'حذف',
                    color: scheme.error,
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

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = color ?? scheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 20, color: color ?? scheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(color: fg, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
