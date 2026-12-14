import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_001/main.dart';
import 'package:bound_b200_001/notes_store.dart';

void main() {
  testWidgets('notes list renders and opens the add note screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(NotesApp(store: NotesStore()));
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });
}
