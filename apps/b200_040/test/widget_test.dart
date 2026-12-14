import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_040/main.dart';

void main() {
  testWidgets('renders the workout log and adds an exercise', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('exerciseNameField')),
      'Bench Press',
    );
    await tester.tap(find.byKey(const Key('saveExerciseButton')));
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.textContaining('3 sets'), findsWidgets);
  });
}
