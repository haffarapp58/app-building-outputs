import 'package:ai/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the chat home with bottom navigation', (tester) async {
    await tester.pumpWidget(const RafiqApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('رفيق AI'), findsWidgets);
    expect(find.text('الدردشة'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
