import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'theme.dart';

final RegExp _amountPattern = RegExp(r'[0-9٠-٩۰-۹.٫]');

class ExpenseSheetResult {
  const ExpenseSheetResult.save({
    required this.amount,
    required this.categoryId,
    required this.note,
    required DateTime this.date,
  }) : delete = false;

  const ExpenseSheetResult.delete()
      : amount = 0,
        categoryId = '',
        note = '',
        date = null,
        delete = true;

  final double amount;
  final String categoryId;
  final String note;
  final DateTime? date;
  final bool delete;
}

class ExpenseSheet extends StatefulWidget {
  const ExpenseSheet({super.key, this.existing});

  final Expense? existing;

  @override
  State<ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<ExpenseSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late String _categoryId;
  late DateTime _date;
  bool _isCustomDate = false;
  String? _amountError;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final existing = widget.existing;
    if (existing != null) {
      _amountController = TextEditingController(
        text: formatAmountInput(existing.amount),
      );
      _noteController = TextEditingController(text: existing.note);
      _categoryId = existing.categoryId;
      _date = existing.date;
      _isCustomDate =
          !isSameDay(existing.date, now) && !_isYesterday(existing.date, now);
    } else {
      _amountController = TextEditingController();
      _noteController = TextEditingController();
      _categoryId = expenseCategories.first.id;
      _date = now;
    }
  }

  bool _isYesterday(DateTime date, DateTime now) {
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    return isSameDay(date, yesterday);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _selectToday() {
    final now = DateTime.now();
    setState(() {
      _date = now;
      _isCustomDate = false;
    });
  }

  void _selectYesterday() {
    final now = DateTime.now();
    setState(() {
      _date = DateTime(
        now.year,
        now.month,
        now.day - 1,
        now.hour,
        now.minute,
      );
      _isCustomDate = false;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = dayKey(now);
    final initial = _date.isAfter(today) ? today : _date;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1, now.month, now.day),
      lastDate: today,
      helpText: 'اختر تاريخ المصروف',
      cancelText: 'إلغاء',
      confirmText: 'اختيار',
    );
    if (picked == null || !mounted) return;
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    setState(() {
      if (isSameDay(picked, today)) {
        _date = now;
        _isCustomDate = false;
      } else {
        _date = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _date.hour,
          _date.minute,
        );
        _isCustomDate = !isSameDay(picked, yesterday);
      }
    });
  }

  void _save() {
    final amount = parseAmount(_amountController.text);
    if (amount == null) {
      setState(() {
        _amountError = 'أدخل مبلغًا صحيحًا أكبر من صفر';
      });
      return;
    }
    if (amount > 1000000) {
      setState(() {
        _amountError = 'المبلغ أكبر من الحد المسموح';
      });
      return;
    }
    Navigator.of(context).pop(
      ExpenseSheetResult.save(
        amount: amount,
        categoryId: _categoryId,
        note: _noteController.text.trim(),
        date: _date,
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final trimmed = existing.note.trim();
    final name = trimmed.isNotEmpty ? trimmed : existing.category.label;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final palette = dialogContext.palette;
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: palette.error.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.delete_outline_rounded,
              color: palette.error,
              size: 26,
            ),
          ),
          title: const Text('حذف المصروف؟', textAlign: TextAlign.center),
          content: Text(
            'سيُحذف «$name» من سجلك، ويمكنك التراجع بعد الحذف.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
                minimumSize: const Size(96, 48),
              ),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    if (confirmed == true) {
      Navigator.of(context).pop(const ExpenseSheetResult.delete());
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;
    final maxHeight =
        ((media.size.height - bottomInset).clamp(0.0, media.size.height)) *
            0.94;
    final now = DateTime.now();
    final todaySelected = !_isCustomDate && isSameDay(_date, now);
    final yesterdaySelected = !_isCustomDate && _isYesterday(_date, now);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Material(
          color: palette.surface,
          clipBehavior: Clip.antiAlias,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Center(
                          child: Container(
                            width: 44,
                            height: 5,
                            decoration: BoxDecoration(
                              color: palette.divider,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    _isEditing ? 'تعديل المصروف' : 'مصروف جديد',
                                    style: textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _isEditing
                                        ? 'عدّل التفاصيل ثم احفظ.'
                                        : 'سجّل مبلغًا جديدًا في ثوانٍ.',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: palette.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_isEditing) ...<Widget>[
                              const SizedBox(width: 8),
                              IconButton(
                                key: const Key('delete-expense'),
                                tooltip: 'حذف المصروف',
                                onPressed: _confirmDelete,
                                icon: const Icon(Icons.delete_outline_rounded),
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      palette.error.withValues(alpha: 0.10),
                                  foregroundColor: palette.error,
                                  minimumSize: const Size(48, 48),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'المبلغ',
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          key: const Key('amount-field'),
                          controller: _amountController,
                          autofocus: true,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          textInputAction: TextInputAction.done,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(_amountPattern),
                            LengthLimitingTextInputFormatter(12),
                          ],
                          onChanged: (_) {
                            if (_amountError != null) {
                              setState(() => _amountError = null);
                            }
                          },
                          style: textTheme.displaySmall?.copyWith(
                            fontSize: 31,
                            fontWeight: FontWeight.w800,
                            color: palette.ink,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                          decoration: InputDecoration(
                            hintText: '0.00',
                            suffixText: 'ر.س',
                            errorText: _amountError,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'الفئة',
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _CategoryPicker(
                          selectedId: _categoryId,
                          onSelected: (String id) =>
                              setState(() => _categoryId = id),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'ملاحظة (اختياري)',
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          key: const Key('note-field'),
                          controller: _noteController,
                          textInputAction: TextInputAction.done,
                          maxLength: 60,
                          style: textTheme.bodyLarge,
                          decoration: InputDecoration(
                            hintText: 'مثال: قهوة الصباح',
                            counterText: '',
                            prefixIcon: Icon(
                              Icons.edit_note_rounded,
                              color: palette.inkMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'التاريخ',
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Expanded(
                              flex: 2,
                              child: _DateChip(
                                label: 'اليوم',
                                selected: todaySelected,
                                onTap: _selectToday,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: _DateChip(
                                label: 'أمس',
                                selected: yesterdaySelected,
                                onTap: _selectYesterday,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 3,
                              child: _DateChip(
                                label: _isCustomDate
                                    ? formatShortDate(_date)
                                    : 'تاريخ آخر',
                                icon: Icons.calendar_month_rounded,
                                selected: _isCustomDate,
                                onTap: _pickDate,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('save-expense'),
                      onPressed: _save,
                      icon: Icon(
                        _isEditing ? Icons.check_rounded : Icons.add_rounded,
                      ),
                      label: Text(
                        _isEditing ? 'حفظ التعديلات' : 'حفظ المصروف',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({required this.selectedId, required this.onSelected});

  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final checkColor =
        brightness == Brightness.dark ? const Color(0xFF10201A) : Colors.white;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const spacing = 8.0;
        const columns = 4;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            for (final category in expenseCategories)
              Semantics(
                button: true,
                selected: selectedId == category.id,
                label: 'فئة ${category.label}',
                excludeSemantics: true,
                child: SizedBox(
                  width: itemWidth,
                  child: Material(
                    color: selectedId == category.id
                        ? category.softFor(brightness)
                        : palette.surface,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: selectedId == category.id
                            ? category.colorFor(brightness)
                            : palette.divider,
                        width: selectedId == category.id ? 1.8 : 1,
                      ),
                    ),
                    child: InkWell(
                      onTap: () => onSelected(category.id),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 80),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 10,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Stack(
                                clipBehavior: Clip.none,
                                children: <Widget>[
                                  Icon(
                                    category.icon,
                                    color: selectedId == category.id
                                        ? category.colorFor(brightness)
                                        : palette.inkMuted,
                                    size: 24,
                                  ),
                                  if (selectedId == category.id)
                                    Positioned(
                                      top: -8,
                                      left: -10,
                                      child: Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: category.colorFor(brightness),
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.check_rounded,
                                          size: 12,
                                          color: checkColor,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 18,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    category.label,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: selectedId == category.id
                                          ? palette.ink
                                          : palette.inkMuted,
                                      fontWeight: selectedId == category.id
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      height: 1.2,
                                    ),
                                  ),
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
          ],
        );
      },
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final leadingIcon = icon ?? (selected ? Icons.check_rounded : null);

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? palette.primarySoft : palette.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? palette.primary : palette.divider,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (leadingIcon != null) ...<Widget>[
                        Icon(
                          leadingIcon,
                          size: 16,
                          color: selected ? palette.primary : palette.inkMuted,
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        label,
                        style: textTheme.labelMedium?.copyWith(
                          color: selected ? palette.primary : palette.ink,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          height: 1.2,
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

class BudgetDialog extends StatefulWidget {
  const BudgetDialog({super.key, required this.initialBudget});

  final double initialBudget;

  @override
  State<BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<BudgetDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: formatAmountInput(widget.initialBudget),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = parseAmount(_controller.text);
    if (value == null) {
      setState(() => _error = 'أدخل مبلغًا صحيحًا أكبر من صفر');
      return;
    }
    if (value > 1000000) {
      setState(() => _error = 'المبلغ أكبر من الحد المسموح');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      icon: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: palette.primarySoft,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.savings_outlined,
          color: palette.primary,
          size: 26,
        ),
      ),
      title: const Text('الميزانية اليومية', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Text(
            'حدّد الحد الذي تريد ألا يتجاوزه مصروف اليوم. يمكنك تغييره في أي وقت.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('budget-field'),
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(_amountPattern),
              LengthLimitingTextInputFormatter(12),
            ],
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _save(),
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              suffixText: 'ر.س',
              errorText: _error,
            ),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          key: const Key('save-budget'),
          onPressed: _save,
          style: FilledButton.styleFrom(
            minimumSize: const Size(96, 48),
            padding: const EdgeInsets.symmetric(horizontal: 22),
          ),
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
