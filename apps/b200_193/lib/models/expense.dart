import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', '🍔', Color(0xFFEF6C00)),
  transport('Transport', '🚌', Color(0xFF1565C0)),
  shopping('Shopping', '🛍️', Color(0xFF8E24AA)),
  bills('Bills', '🧾', Color(0xFF00838F)),
  health('Health', '💊', Color(0xFFC62828)),
  entertainment('Fun', '🎬', Color(0xFF6A1B9A)),
  other('Other', '📦', Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.emoji, this.color);

  final String label;
  final String emoji;
  final Color color;
}

class Expense {
  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
}
