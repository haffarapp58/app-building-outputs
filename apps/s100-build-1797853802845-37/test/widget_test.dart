import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_37/app.dart';

void main() {
  testWidgets('shows the daily checklist on launch', (tester) async {
    await tester.pumpWidget(const Stress37App());
    await tester.pump();

    expect(find.text('Stress 37'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Drink eight glasses of water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
