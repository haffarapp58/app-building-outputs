import 'package:bound_b200_137/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const BoundApp());

    expect(find.text('Bound b200_137'), findsOneWidget);
    expect(find.byKey(const Key('habit_list')), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('New habit'), findsOneWidget);
  });
}
