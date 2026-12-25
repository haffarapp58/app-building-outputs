import 'package:fireworks_fun/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Fireworks Fun opens on the interactive sky screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FireworksFunApp());
    await tester.pump();

    expect(find.text('Fireworks Fun'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('المس السماء لإطلاق الألعاب النارية'), findsOneWidget);
    expect(find.text('أطلق عرضاً'), findsOneWidget);
    expect(find.byIcon(Icons.touch_app), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
