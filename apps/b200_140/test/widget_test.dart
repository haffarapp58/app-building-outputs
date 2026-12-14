import 'package:bound_b200_140/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the workout log home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('No workouts yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
