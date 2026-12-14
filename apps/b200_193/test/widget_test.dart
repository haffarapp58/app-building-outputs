import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_193/main.dart';

void main() {
  testWidgets('shows the expense tracker home screen', (tester) async {
    await tester.pumpWidget(const ExpenseApp());
    await tester.pumpAndSettle();

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
