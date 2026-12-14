import 'package:bound_b200_166/main.dart';
import 'package:bound_b200_166/notes_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the notes list with an empty state', (tester) async {
    await tester.pumpWidget(NotesApp(store: NotesStore()));

    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
  });
}
