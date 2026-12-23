import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('shows the Arabic library shell', (tester) async {
    await tester.pumpWidget(const MyLibraryApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('مكتبتي'), findsWidgets);
    expect(find.text('الرئيسية'), findsOneWidget);
  });
}
