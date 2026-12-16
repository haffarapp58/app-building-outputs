import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lensflow/app.dart';

void main() {
  testWidgets('LensFlow opens on a populated visual feed',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LensFlowApp());
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('LensFlow'), findsOneWidget);
    expect(find.text('الخلاصة'), findsOneWidget);
    expect(find.text('الريلز'), findsOneWidget);
    expect(find.text('مختارة بعناية'), findsOneWidget);
    expect(find.text('ضوء الساعة السابعة'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
