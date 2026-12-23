import 'package:flutter/foundation.dart';

import 'models.dart';

enum ReportPeriod { month, week }

class ExpenseStore extends ChangeNotifier {
  ExpenseStore({
    required List<Expense> initialExpenses,
    double dailyBudget = 250,
    int nextId = 100,
  })  : _expenses = List<Expense>.of(initialExpenses),
        _dailyBudget = dailyBudget,
        _nextId = nextId;

  factory ExpenseStore.seeded({DateTime? clock}) {
    final now = clock ?? DateTime.now();
    final today = dayKey(now);
    final elapsed = now.difference(today).inMilliseconds;
    DateTime earlier(int numerator, int denominator) => today.add(
          Duration(milliseconds: (elapsed * numerator / denominator).round()),
        );

    final yesterday = DateTime(now.year, now.month, now.day - 1, 19, 10);
    final twoDaysAgo = DateTime(now.year, now.month, now.day - 2, 17, 45);

    return ExpenseStore(
      nextId: 20,
      initialExpenses: <Expense>[
        Expense(
          id: 'seed-1',
          amount: 18,
          categoryId: 'food',
          note: 'قهوة الصباح',
          date: earlier(2, 10),
        ),
        Expense(
          id: 'seed-2',
          amount: 6.5,
          categoryId: 'transport',
          note: 'تذكرة المترو',
          date: earlier(4, 10),
        ),
        Expense(
          id: 'seed-3',
          amount: 45,
          categoryId: 'food',
          note: 'غداء عمل',
          date: earlier(7, 10),
        ),
        Expense(
          id: 'seed-4',
          amount: 74,
          categoryId: 'home',
          note: 'بقالة الحي',
          date: earlier(9, 10),
        ),
        Expense(
          id: 'seed-5',
          amount: 62,
          categoryId: 'health',
          note: 'صيدلية',
          date: yesterday,
        ),
        Expense(
          id: 'seed-6',
          amount: 55,
          categoryId: 'entertainment',
          note: 'كتاب وقهوة',
          date: DateTime(now.year, now.month, now.day - 1, 15, 30),
        ),
        Expense(
          id: 'seed-7',
          amount: 128,
          categoryId: 'bills',
          note: 'فاتورة الكهرباء',
          date: twoDaysAgo,
        ),
        Expense(
          id: 'seed-8',
          amount: 90,
          categoryId: 'shopping',
          note: 'هدية للعائلة',
          date: DateTime(now.year, now.month, now.day - 2, 13, 20),
        ),
      ],
    );
  }

  final List<Expense> _expenses;
  double _dailyBudget;
  int _nextId;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  double get dailyBudget => _dailyBudget;

  List<Expense> get sorted {
    final list = List<Expense>.of(_expenses);
    list.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      if (byDate != 0) return byDate;
      return b.id.compareTo(a.id);
    });
    return list;
  }

  List<Expense> get recent => sorted.take(4).toList();

  double get todayTotal => totalOn(DateTime.now());

  int get todayCount {
    final now = DateTime.now();
    return _expenses.where((expense) => isSameDay(expense.date, now)).length;
  }

  double get lastSevenDaysTotal =>
      totalFor(expensesForPeriod(ReportPeriod.week));

  double get monthTotal => totalFor(expensesForPeriod(ReportPeriod.month));

  int get lastSevenDaysCount => expensesForPeriod(ReportPeriod.week).length;

  int get monthCount => expensesForPeriod(ReportPeriod.month).length;

  Expense addExpense({
    required double amount,
    required String categoryId,
    required String note,
    required DateTime date,
  }) {
    final expense = Expense(
      id: 'expense-${_nextId++}',
      amount: amount,
      categoryId: categoryId,
      note: note.trim(),
      date: date,
    );
    _expenses.add(expense);
    notifyListeners();
    return expense;
  }

  void updateExpense(
    String id, {
    required double amount,
    required String categoryId,
    required String note,
    required DateTime date,
  }) {
    final index = _expenses.indexWhere((expense) => expense.id == id);
    if (index == -1) return;
    _expenses[index] = _expenses[index].copyWith(
      amount: amount,
      categoryId: categoryId,
      note: note.trim(),
      date: date,
    );
    notifyListeners();
  }

  Expense? removeExpense(String id) {
    final index = _expenses.indexWhere((expense) => expense.id == id);
    if (index == -1) return null;
    final removed = _expenses.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreExpense(Expense expense) {
    if (_expenses.any((item) => item.id == expense.id)) return;
    _expenses.add(expense);
    notifyListeners();
  }

  void setBudget(double value) {
    if (value <= 0) return;
    _dailyBudget = value;
    notifyListeners();
  }

  double totalOn(DateTime day) {
    var total = 0.0;
    for (final expense in _expenses) {
      if (isSameDay(expense.date, day)) total += expense.amount;
    }
    return total;
  }

  double totalFor(Iterable<Expense> items) {
    var total = 0.0;
    for (final expense in items) {
      total += expense.amount;
    }
    return total;
  }

  List<Expense> expensesForPeriod(ReportPeriod period, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final DateTime start;
    if (period == ReportPeriod.week) {
      start = DateTime(reference.year, reference.month, reference.day - 6);
    } else {
      start = DateTime(reference.year, reference.month, 1);
    }
    final end = DateTime(reference.year, reference.month, reference.day + 1);
    return sorted
        .where((expense) =>
            !expense.date.isBefore(start) && expense.date.isBefore(end))
        .toList();
  }

  Map<String, double> categoryTotals(Iterable<Expense> items) {
    final totals = <String, double>{
      for (final category in expenseCategories) category.id: 0,
    };
    for (final expense in items) {
      totals[expense.categoryId] =
          (totals[expense.categoryId] ?? 0) + expense.amount;
    }
    return totals;
  }

  Map<String, int> categoryCounts(Iterable<Expense> items) {
    final counts = <String, int>{
      for (final category in expenseCategories) category.id: 0,
    };
    for (final expense in items) {
      counts[expense.categoryId] = (counts[expense.categoryId] ?? 0) + 1;
    }
    return counts;
  }

  List<DailySpend> lastSevenDays({DateTime? now}) {
    final reference = now ?? DateTime.now();
    return List<DailySpend>.generate(7, (index) {
      final day = DateTime(
        reference.year,
        reference.month,
        reference.day - (6 - index),
      );
      return DailySpend(day: day, total: totalOn(day));
    });
  }

  int activeDays(Iterable<Expense> items) {
    final days = <DateTime>{};
    for (final expense in items) {
      days.add(dayKey(expense.date));
    }
    return days.isEmpty ? 1 : days.length;
  }
}
