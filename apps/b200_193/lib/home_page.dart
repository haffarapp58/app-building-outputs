import 'package:flutter/material.dart';

import 'add_expense_sheet.dart';
import 'expense_store.dart';
import 'models/expense.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ExpenseStore _store = ExpenseStore(initial: _seedExpenses());
  ExpenseCategory? _filter;

  static List<Expense> _seedExpenses() {
    final now = DateTime.now();
    return [
      Expense(
        id: '1',
        title: 'Coffee & croissant',
        amount: 6.50,
        category: ExpenseCategory.food,
        date: now,
      ),
      Expense(
        id: '2',
        title: 'Bus pass',
        amount: 2.75,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: '3',
        title: 'Groceries',
        amount: 42.30,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: '4',
        title: 'Streaming subscription',
        amount: 9.99,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: '5',
        title: 'Pharmacy',
        amount: 12.40,
        category: ExpenseCategory.health,
        date: now.subtract(const Duration(days: 4)),
      ),
    ];
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openAddExpense() async {
    final expense = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddExpenseSheet(),
    );
    if (expense == null) return;
    _store.add(expense);
    if (_filter != null && _filter != expense.category) {
      setState(() => _filter = null);
    }
  }

  void _delete(Expense expense) {
    _store.remove(expense.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${expense.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.add(expense),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddExpense,
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            final visible = _store.filtered(_filter);
            final total = _store.totalFor(_filter);
            return Column(
              children: [
                _SummaryCard(
                  total: total,
                  count: visible.length,
                  category: _filter,
                ),
                _CategoryFilters(
                  selected: _filter,
                  onSelected: (category) => setState(() => _filter = category),
                ),
                Expanded(
                  child: visible.isEmpty
                      ? _EmptyState(category: _filter)
                      : ListView.separated(
                          padding:
                              const EdgeInsets.fromLTRB(16, 8, 16, 96),
                          itemCount: visible.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final expense = visible[index];
                            return _ExpenseTile(
                              expense: expense,
                              onDelete: () => _delete(expense),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.count,
    required this.category,
  });

  final double total;
  final int count;
  final ExpenseCategory? category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category == null
                            ? 'Total spent'
                            : '${category!.label} spending',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${total.toStringAsFixed(2)}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 26,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '$count expense${count == 1 ? '' : 's'}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({
    required this.selected,
    required this.onSelected,
  });

  final ExpenseCategory? selected;
  final ValueChanged<ExpenseCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final category in ExpenseCategory.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text('${category.emoji} ${category.label}'),
              selected: selected == category,
              onSelected: (_) => onSelected(category),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense, required this.onDelete});

  final Expense expense;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = expense.category;
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: category.color.withValues(alpha: 0.15),
          child: Text(category.emoji, style: const TextStyle(fontSize: 20)),
        ),
        title: Text(
          expense.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('${category.label} · ${_formatDate(expense.date)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '\$${expense.amount.toStringAsFixed(2)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete expense',
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.category});

  final ExpenseCategory? category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              category == null
                  ? 'No expenses yet'
                  : 'No ${category!.label.toLowerCase()} expenses',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Tap "Add expense" to record something new.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  return '${months[date.month - 1]} ${date.day}';
}
