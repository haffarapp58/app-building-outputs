import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_125/main.dart';

void main() {
  testWidgets('renders the workout log home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkoutApp());
    await tester.pumpAndSettle();

    expect(find.text('FitLog'), findsOneWidget);
    expect(find.text('Your training'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
