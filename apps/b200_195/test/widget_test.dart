import 'package:bound_b200_195/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('logs an exercise with sets and reps', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Add exercise'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);

    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();

    expect(find.text('New exercise'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('exerciseNameField')),
      'Bench Press',
    );
    await tester.tap(find.byKey(const Key('submitExerciseButton')));
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.textContaining('3 sets × 10 reps'), findsOneWidget);
    expect(find.text('No exercises yet'), findsNothing);
  });
}
