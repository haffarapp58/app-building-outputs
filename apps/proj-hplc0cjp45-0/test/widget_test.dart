import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('dashboard loads and main destinations are reachable', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DukkanApp());
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('دكان بلس'), findsAtLeastNWidgets(1));
    expect(find.text('مبيعات اليوم'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('المنتجات'));
    await tester.pumpAndSettle();

    expect(find.text('إضافة منتج'), findsOneWidget);
  });
}
