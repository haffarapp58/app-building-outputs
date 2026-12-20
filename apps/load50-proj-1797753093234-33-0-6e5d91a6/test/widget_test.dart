import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_33_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(const Load330App());
    await tester.pumpAndSettle();

    expect(find.text('Load 33-0'), findsWidgets);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });
}
