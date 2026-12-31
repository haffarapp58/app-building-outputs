import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'formatters.dart';
import 'models.dart';
import 'theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
    this.borderRadius = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(borderRadius);
    final content = Padding(padding: padding, child: child);
    return Material(
      color: color ?? scheme.surfaceContainerLow,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, borderRadius: radius, child: content),
    );
  }
}

class ProductAvatar extends StatelessWidget {
  const ProductAvatar({
    super.key,
    required this.emoji,
    this.size = 48,
    this.background,
  });

  final String emoji;
  final double size;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? scheme.secondaryContainer.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        emoji,
        textScaler: TextScaler.noScaling,
        style: TextStyle(fontSize: size * 0.5, height: 1),
      ),
    );
  }
}

class StockBadge extends StatelessWidget {
  const StockBadge({
    super.key,
    required this.product,
    this.showQuantity = true,
  });

  final Product product;
  final bool showQuantity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (
      ToneColors tone,
      String label,
      IconData icon,
    ) = switch (product.status) {
      StockStatus.inStock => (
        successTone(context),
        'متوفر',
        Icons.check_circle_outline_rounded,
      ),
      StockStatus.low => (
        warningTone(context),
        'مخزون منخفض',
        Icons.warning_amber_rounded,
      ),
      StockStatus.out => (
        dangerTone(context),
        'نفد المخزون',
        Icons.error_outline_rounded,
      ),
    };
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: tone.background,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 16, color: tone.foreground),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: tone.foreground,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showQuantity)
          Text(
            'المتوفر: ${formatCount(product.stock)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    this.foreground,
    this.background,
  });

  final IconData icon;
  final String label;
  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = foreground ?? scheme.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background ?? scheme.surface.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.filledAction = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool filledAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 34, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 16),
            if (filledAction)
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add_rounded),
                label: Text(actionLabel!),
              )
            else
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

void showAppSnack(
  BuildContext context,
  String message, {
  bool isError = false,
  SnackBarAction? action,
}) {
  final scheme = Theme.of(context).colorScheme;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      backgroundColor: isError ? scheme.error : scheme.inverseSurface,
      content: Row(
        children: <Widget>[
          Icon(
            isError
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            size: 20,
            color: isError ? scheme.onError : scheme.onInverseSurface,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: isError ? scheme.onError : scheme.onInverseSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      action: action,
    ),
  );
}

Future<T?> _showAppSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext context, ScrollController controller)
  builder,
  required double initialSize,
  required double minSize,
  required double maxSize,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: initialSize,
        minChildSize: minSize,
        maxChildSize: maxSize,
        snap: true,
        snapSizes: <double>[initialSize],
        builder: (context, scrollController) =>
            builder(context, scrollController),
      );
    },
  );
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

double? _parseDecimal(String raw) {
  final normalized = raw
      .trim()
      .replaceAll('٫', '.')
      .replaceAll('٬', '')
      .replaceAll(',', '.');
  return double.tryParse(normalized);
}

String _plainNumber(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}

Future<void> openProductFormFlow(
  BuildContext context,
  AppState state, {
  Product? product,
}) async {
  final saved = await _showAppSheet<Product>(
    context,
    initialSize: 0.93,
    minSize: 0.6,
    maxSize: 0.97,
    builder: (sheetContext, controller) => _ProductFormSheet(
      state: state,
      product: product,
      scrollController: controller,
    ),
  );
  if (saved == null || !context.mounted) return;
  showAppSnack(
    context,
    product == null
        ? 'تمت إضافة «${saved.name}» إلى المنتجات.'
        : 'تم حفظ تعديلات «${saved.name}».',
  );
}

class _ProductFormSheet extends StatefulWidget {
  const _ProductFormSheet({
    required this.state,
    required this.scrollController,
    this.product,
  });

  final AppState state;
  final Product? product;
  final ScrollController scrollController;

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late final TextEditingController _threshold;
  late String _emoji;
  late String _category;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _name = TextEditingController(text: product?.name ?? '');
    _price = TextEditingController(
      text: product == null ? '' : _plainNumber(product.price),
    );
    _stock = TextEditingController(text: product?.stock.toString() ?? '');
    _threshold = TextEditingController(
      text: product?.lowStockThreshold.toString() ?? '5',
    );
    _emoji = product?.emoji ?? kProductEmojis.first;
    _category = product?.category ?? kCategories.first;
    if (!kCategories.contains(_category)) _category = kCategories.last;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _threshold.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final name = _name.text.trim();
    final price = _parseDecimal(_price.text) ?? 0;
    final stock = int.tryParse(_stock.text.trim()) ?? 0;
    final threshold = int.tryParse(_threshold.text.trim()) ?? 0;

    final Product saved;
    if (_isEditing) {
      final updated = widget.product!.copyWith(
        name: name,
        category: _category,
        emoji: _emoji,
        price: price,
        stock: stock,
        lowStockThreshold: threshold,
      );
      saved = widget.state.updateProduct(updated) ?? updated;
    } else {
      saved = widget.state.addProduct(
        name: name,
        category: _category,
        emoji: _emoji,
        price: price,
        stock: stock,
        lowStockThreshold: threshold,
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Form(
      key: _formKey,
      child: ListView(
        controller: widget.scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset),
        children: <Widget>[
          _SheetHeader(
            title: _isEditing ? 'تعديل المنتج' : 'إضافة منتج جديد',
            subtitle: _isEditing
                ? 'حدّث التفاصيل وسيبقى سجل المبيعات السابق كما هو.'
                : 'أدخل تفاصيل المنتج ليظهر في المخزون وقائمة البيع.',
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _name,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'اسم المنتج',
              hintText: 'مثال: تمر سكري',
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return 'اكتب اسم المنتج';
              if (text.length < 2) return 'الاسم قصير جداً';
              return null;
            },
          ),
          const SizedBox(height: 16),
          Text('رمز المنتج', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kProductEmojis.map((emoji) {
              final selected = emoji == _emoji;
              return ChoiceChip(
                label: Text(
                  emoji,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 21, height: 1.2),
                ),
                selected: selected,
                showCheckmark: false,
                selectedColor: scheme.secondaryContainer,
                side: BorderSide(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 1.6 : 1,
                ),
                onSelected: (_) => setState(() => _emoji = emoji),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _category,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'التصنيف'),
            items: kCategories
                .map(
                  (category) => DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _category = value);
            },
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'السعر (ر.س)',
                    hintText: '0.00',
                  ),
                  validator: (value) {
                    final price = _parseDecimal(value ?? '');
                    if (price == null) return 'أدخل سعراً صحيحاً';
                    if (price <= 0) return 'السعر يجب أن يكون أكبر من صفر';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _stock,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'المخزون',
                    hintText: '0',
                  ),
                  validator: (value) {
                    final stock = int.tryParse((value ?? '').trim());
                    if (stock == null) return 'أدخل عدداً صحيحاً';
                    if (stock < 0) return 'المخزون لا يكون سالباً';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _threshold,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'حد التنبيه للمخزون المنخفض',
              hintText: '5',
              helperText:
                  'ينبّهك التطبيق عند وصول المخزون إلى هذا الحد أو أقل.',
              helperMaxLines: 3,
            ),
            validator: (value) {
              final threshold = int.tryParse((value ?? '').trim());
              if (threshold == null) return 'أدخل عدداً صحيحاً';
              if (threshold < 0) return 'الحد لا يكون سالباً';
              return null;
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(_isEditing ? 'حفظ التعديلات' : 'إضافة المنتج'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> openRestockFlow(
  BuildContext context,
  AppState state,
  Product product,
) async {
  final added = await _showAppSheet<int>(
    context,
    initialSize: 0.62,
    minSize: 0.45,
    maxSize: 0.9,
    builder: (sheetContext, controller) => _RestockSheet(
      state: state,
      product: product,
      scrollController: controller,
    ),
  );
  if (added == null || !context.mounted) return;
  showAppSnack(
    context,
    'تمت إضافة ${formatCount(added)} إلى مخزون «${product.name}».',
  );
}

class _RestockSheet extends StatefulWidget {
  const _RestockSheet({
    required this.state,
    required this.product,
    required this.scrollController,
  });

  final AppState state;
  final Product product;
  final ScrollController scrollController;

  @override
  State<_RestockSheet> createState() => _RestockSheetState();
}

class _RestockSheetState extends State<_RestockSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _quantity = TextEditingController(text: '6');

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  void _setQuick(int amount) {
    _quantity.text = amount.toString();
    _quantity.selection = TextSelection.collapsed(
      offset: _quantity.text.length,
    );
    setState(() {});
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final quantity = int.parse(_quantity.text.trim());
    final ok = widget.state.restock(widget.product.id, quantity);
    if (!ok) {
      setState(() {});
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(quantity);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current =
        widget.state.productById(widget.product.id) ?? widget.product;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Form(
      key: _formKey,
      child: ListView(
        controller: widget.scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset),
        children: <Widget>[
          const _SheetHeader(
            title: 'إعادة تعبئة المخزون',
            subtitle: 'أضف الكمية الواردة وسيتحدث المخزون فوراً.',
          ),
          const SizedBox(height: 16),
          AppCard(
            color: scheme.surfaceContainerHigh,
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ProductAvatar(emoji: current.emoji, size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(current.name, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      StockBadge(product: current),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _quantity,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'الكمية المضافة',
              hintText: '6',
            ),
            validator: (value) {
              final quantity = int.tryParse((value ?? '').trim());
              if (quantity == null) return 'أدخل كمية صحيحة';
              if (quantity <= 0) return 'الكمية يجب أن تكون أكبر من صفر';
              if (quantity > 1000000) return 'الكمية كبيرة جداً';
              return null;
            },
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              ActionChip(
                label: const Text('+6'),
                onPressed: () => _setQuick(6),
              ),
              ActionChip(
                label: const Text('+12'),
                onPressed: () => _setQuick(12),
              ),
              ActionChip(
                label: const Text('+24'),
                onPressed: () => _setQuick(24),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.add_box_outlined),
              label: const Text('إضافة إلى المخزون'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> openSaleFlow(
  BuildContext context,
  AppState state, {
  VoidCallback? onNeedProducts,
}) async {
  if (state.sellableProducts.isEmpty) {
    showAppSnack(
      context,
      'لا توجد منتجات متوفرة للبيع. أضف منتجاً أو أعد تعبئة المخزون أولاً.',
      action: onNeedProducts == null
          ? null
          : SnackBarAction(label: 'المنتجات', onPressed: onNeedProducts),
    );
    return;
  }
  final sale = await _showAppSheet<Sale>(
    context,
    initialSize: 0.9,
    minSize: 0.55,
    maxSize: 0.96,
    builder: (sheetContext, controller) =>
        _SaleSheet(state: state, scrollController: controller),
  );
  if (sale == null || !context.mounted) return;
  showAppSnack(
    context,
    'تم تسجيل بيع «${sale.productName}» وتحديث المخزون تلقائياً.',
  );
}

class _SaleSheet extends StatefulWidget {
  const _SaleSheet({required this.state, required this.scrollController});

  final AppState state;
  final ScrollController scrollController;

  @override
  State<_SaleSheet> createState() => _SaleSheetState();
}

class _SaleSheetState extends State<_SaleSheet> {
  String? _selectedId;
  int _quantity = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    final sellable = widget.state.sellableProducts;
    if (sellable.isNotEmpty) _selectedId = sellable.first.id;
  }

  Product? get _selected {
    final id = _selectedId;
    if (id == null) return null;
    final product = widget.state.productById(id);
    if (product == null || product.stock <= 0) return null;
    return product;
  }

  void _select(String? id) {
    setState(() {
      _selectedId = id;
      _quantity = 1;
      _error = null;
    });
  }

  void _changeQuantity(int delta) {
    final product = _selected;
    if (product == null) return;
    final next = (_quantity + delta).clamp(1, product.stock);
    if (next == _quantity) return;
    HapticFeedback.selectionClick();
    setState(() {
      _quantity = next;
      _error = null;
    });
  }

  void _confirm() {
    final product = _selected;
    if (product == null) {
      setState(() => _error = 'اختر منتجاً متوفراً أولاً.');
      return;
    }
    if (product.stock <= 0) {
      setState(() => _error = 'نفد المخزون من هذا المنتج.');
      return;
    }
    if (_quantity <= 0) {
      setState(() => _error = 'أدخل كمية صحيحة.');
      return;
    }
    if (_quantity > product.stock) {
      setState(() => _error = 'الكمية المطلوبة أكبر من المخزون المتوفر.');
      return;
    }
    final sale = widget.state.recordSale(product.id, _quantity);
    if (sale == null) {
      setState(
        () => _error = 'تعذر إتمام البيع، تحقق من الكمية المتوفرة في المخزون.',
      );
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(sale);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final sellable = widget.state.sellableProducts;
    final selected = _selected;

    return ListView(
      controller: widget.scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset),
      children: <Widget>[
        _SheetHeader(
          title: 'تسجيل بيع',
          subtitle:
              'اختر المنتج والكمية، وسيُخصم المخزون تلقائياً عند التأكيد.',
        ),
        const SizedBox(height: 20),
        if (sellable.isEmpty)
          EmptyState(
            icon: Icons.remove_shopping_cart_outlined,
            title: 'لا توجد منتجات متاحة',
            message:
                'كل المنتجات نفدت من المخزون. أعد التعبئة أو أضف منتجاً أولاً.',
            actionLabel: 'إغلاق',
            onAction: () => Navigator.of(context).pop(),
          )
        else ...<Widget>[
          DropdownButtonFormField<String>(
            initialValue: selected?.id,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'المنتج',
              prefixIcon: Icon(Icons.inventory_2_outlined),
            ),
            items: sellable
                .map(
                  (product) => DropdownMenuItem<String>(
                    value: product.id,
                    child: Text(
                      '${product.emoji} ${product.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: _select,
          ),
          const SizedBox(height: 16),
          if (selected != null) ...<Widget>[
            AppCard(
              color: scheme.surfaceContainerHigh,
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ProductAvatar(emoji: selected.emoji, size: 50),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          selected.name,
                          style: theme.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Text(
                              '${money(selected.price)} للقطعة',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'المتوفر: ${formatCount(selected.stock)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('الكمية', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'حتى ${formatCount(selected.stock)} قطعة',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'إنقاص الكمية',
                  onPressed: _quantity > 1 ? () => _changeQuantity(-1) : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    formatCount(_quantity),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'زيادة الكمية',
                  onPressed: _quantity < selected.stock
                      ? () => _changeQuantity(1)
                      : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppCard(
              color: scheme.primaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'الإجمالي',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        money(selected.price * _quantity),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline_rounded,
                      size: 20,
                      color: scheme.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _confirm,
                icon: const Icon(Icons.point_of_sale_outlined),
                label: const Text('تأكيد البيع'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
            ),
          ] else ...<Widget>[
            AppCard(
              color: scheme.surfaceContainerHigh,
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    size: 32,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'اختر منتجاً متوفراً من القائمة لعرض السعر والمخزون.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

Future<void> voidSaleFlow(
  BuildContext context,
  AppState state,
  Sale sale,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final scheme = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        icon: Icon(Icons.undo_rounded, color: scheme.error),
        title: const Text('إلغاء عملية البيع؟'),
        content: Text(
          'ستُلغى عملية بيع ${formatCount(sale.quantity)} × ${sale.productName} بمبلغ ${money(sale.total)}، وستعود الكمية إلى المخزون تلقائياً.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('تراجع'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('إلغاء البيع'),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return;
  final restored = state.voidSale(sale.id);
  if (!restored) {
    showAppSnack(context, 'تعذر العثور على العملية.', isError: true);
    return;
  }
  HapticFeedback.mediumImpact();
  showAppSnack(context, 'أُلغيت العملية وأُعيدت الكمية إلى المخزون.');
}

Future<void> deleteProductFlow(
  BuildContext context,
  AppState state,
  Product product,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final scheme = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
        title: const Text('حذف المنتج؟'),
        content: Text(
          'سيُحذف «${product.name}» من قائمة المخزون. ستبقى عمليات البيع السابقة الخاصة به في السجل.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('تراجع'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف المنتج'),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return;
  final removed = state.deleteProduct(product.id);
  if (!removed) {
    showAppSnack(context, 'تعذر العثور على المنتج.', isError: true);
    return;
  }
  HapticFeedback.mediumImpact();
  showAppSnack(context, 'تم حذف «${product.name}» من المنتجات.');
}
