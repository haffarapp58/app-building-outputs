import 'package:flutter/material.dart';
import 'package:flutter_app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('يعرض التطبيق شاشة المباريات وشريط التنقل', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MatchesNewsApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('مباشر الآن'), findsOneWidget);
    expect(find.text('المباريات'), findsWidgets);
  });
}
