import 'package:flutter/foundation.dart';

import 'models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? initial}) : _expenses = [...?initial];

  final List<Expense> _expenses;

  List<Expense> get expenses => List.unmodifiable(_expenses);

  List<Expense> filtered(ExpenseCategory? category) {
    if (category == null) return expenses;
    return _expenses.where((e) => e.category == category).toList();
  }

  double totalFor(ExpenseCategory? category) =>
      filtered(category).fold(0, (sum, e) => sum + e.amount);

  void add(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
