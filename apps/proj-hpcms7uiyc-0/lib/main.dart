import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'models.dart';
import 'screens.dart';
import 'sheets.dart';
import 'store.dart';
import 'theme.dart';

void main() {
  runApp(const DailySpendApp());
}

class DailySpendApp extends StatefulWidget {
  const DailySpendApp({super.key, this.store});

  final ExpenseStore? store;

  @override
  State<DailySpendApp> createState() => _DailySpendAppState();
}

class _DailySpendAppState extends State<DailySpendApp> {
  late final ExpenseStore _store = widget.store ?? ExpenseStore.seeded();
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void dispose() {
    if (widget.store == null) _store.dispose();
    super.dispose();
  }

  void _toggleTheme(Brightness current) {
    setState(() {
      _themeMode =
          current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daily Spend',
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: _themeMode,
      home: _RootShell(store: _store, onToggleTheme: _toggleTheme),
    );
  }
}

class _RootShell extends StatefulWidget {
  const _RootShell({required this.store, required this.onToggleTheme});

  final ExpenseStore store;
  final ValueChanged<Brightness> onToggleTheme;

  @override
  State<_RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<_RootShell> {
  int _tab = 0;

  void _toggleTheme() {
    widget.onToggleTheme(Theme.of(context).brightness);
  }

  void _showSnack(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 104),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(label: actionLabel, onPressed: onAction)
            : null,
      ),
    );
  }

  Future<void> _openExpenseSheet([Expense? expense]) async {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final result = await showModalBottomSheet<ExpenseSheetResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.48),
      sheetAnimationStyle: AnimationStyle(
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
        reverseDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
      ),
      builder: (BuildContext sheetContext) => ExpenseSheet(existing: expense),
    );
    if (!mounted || result == null) return;

    if (result.delete) {
      if (expense == null) return;
      final removed = widget.store.removeExpense(expense.id);
      if (removed != null) {
        _showSnack(
          'تم حذف المصروف',
          actionLabel: 'تراجع',
          onAction: () => widget.store.restoreExpense(removed),
        );
      }
      return;
    }

    final date = result.date ?? DateTime.now();
    if (expense == null) {
      final added = widget.store.addExpense(
        amount: result.amount,
        categoryId: result.categoryId,
        note: result.note,
        date: date,
      );
      _showSnack(
        'تمت إضافة المصروف',
        actionLabel: 'تراجع',
        onAction: () => widget.store.removeExpense(added.id),
      );
    } else {
      widget.store.updateExpense(
        expense.id,
        amount: result.amount,
        categoryId: result.categoryId,
        note: result.note,
        date: date,
      );
      _showSnack('تم تحديث المصروف');
    }
  }

  Future<void> _editBudget() async {
    final initial = widget.store.dailyBudget;
    final value = await showDialog<double>(
      context: context,
      builder: (BuildContext dialogContext) =>
          BudgetDialog(initialBudget: initial),
    );
    if (!mounted || value == null) return;
    widget.store.setBudget(value);
    _showSnack('تم تحديث الميزانية اليومية');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AnimatedBuilder(
      animation: widget.store,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          backgroundColor: palette.bg,
          body: Stack(
            children: <Widget>[
              Positioned.fill(
                child: SafeArea(
                  top: true,
                  bottom: false,
                  child: IndexedStack(
                    index: _tab,
                    children: <Widget>[
                      HomeScreen(
                        store: widget.store,
                        onAdd: () => _openExpenseSheet(),
                        onEdit: (Expense expense) => _openExpenseSheet(expense),
                        onSeeAll: () => setState(() => _tab = 1),
                        onToggleTheme: _toggleTheme,
                      ),
                      HistoryScreen(
                        store: widget.store,
                        onAdd: () => _openExpenseSheet(),
                        onEdit: (Expense expense) => _openExpenseSheet(expense),
                        onToggleTheme: _toggleTheme,
                      ),
                      ReportsScreen(
                        store: widget.store,
                        onAdd: () => _openExpenseSheet(),
                        onEditBudget: _editBudget,
                        onToggleTheme: _toggleTheme,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _LedgerDock(
                  index: _tab,
                  onSelect: (int index) => setState(() => _tab = index),
                  onAdd: () => _openExpenseSheet(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LedgerDock extends StatelessWidget {
  const _LedgerDock({
    required this.index,
    required this.onSelect,
    required this.onAdd,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: 82,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: palette.divider),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: palette.shadow.withValues(alpha: isDark ? 0.46 : 0.11),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _DockTab(
                icon: Icons.home_rounded,
                outlinedIcon: Icons.home_outlined,
                label: 'الرئيسية',
                selected: index == 0,
                onTap: () => onSelect(0),
              ),
            ),
            Expanded(
              child: _DockTab(
                icon: Icons.receipt_long_rounded,
                outlinedIcon: Icons.receipt_long_outlined,
                label: 'السجل',
                selected: index == 1,
                onTap: () => onSelect(1),
              ),
            ),
            Expanded(child: _AddKey(onTap: onAdd)),
            Expanded(
              child: _DockTab(
                icon: Icons.pie_chart_rounded,
                outlinedIcon: Icons.pie_chart_outline_rounded,
                label: 'التقارير',
                selected: index == 2,
                onTap: () => onSelect(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockTab extends StatelessWidget {
  const _DockTab({
    required this.icon,
    required this.outlinedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData outlinedIcon;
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
      label: selected ? '$label، الصفحة الحالية' : label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 58,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? palette.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  selected ? icon : outlinedIcon,
                  size: 23,
                  color: selected ? palette.primary : palette.inkMuted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                style: textTheme.labelSmall?.copyWith(
                  color: selected ? palette.primary : palette.inkMuted,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddKey extends StatelessWidget {
  const _AddKey({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: 'إضافة مصروف',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('dock-add'),
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: palette.accent,
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: palette.accent.withValues(alpha: 0.32),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.add_rounded,
                  color: palette.onAccent,
                  size: 28,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'إضافة',
                maxLines: 1,
                style: textTheme.labelSmall?.copyWith(
                  color: palette.accent,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
