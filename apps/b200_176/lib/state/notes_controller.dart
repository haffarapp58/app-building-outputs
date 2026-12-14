import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesController extends ChangeNotifier {
  NotesController({List<Note>? initialNotes})
      : _notes = List<Note>.of(initialNotes ?? const <Note>[]);

  factory NotesController.seeded() {
    final now = DateTime.now();
    return NotesController(
      initialNotes: <Note>[
        Note(
          id: 'seed-1',
          title: 'Welcome to Bound b200_176',
          body:
              'This is a simple notes app. Tap the new note button to write '
              'something, tap a note to read it, or swipe a note away to '
              'delete it.',
          createdAt: now,
        ),
        Note(
          id: 'seed-2',
          title: 'Ideas',
          body: 'Pick up groceries.\nCall the dentist.\nTry the new ramen place.',
          createdAt: now.subtract(const Duration(hours: 6)),
        ),
      ],
    );
  }

  final List<Note> _notes;
  int _counter = 0;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  Note addNote({required String title, required String body}) {
    _counter += 1;
    final note = Note(
      id: 'note-${DateTime.now().microsecondsSinceEpoch}-$_counter',
      title: title.trim(),
      body: body.trim(),
      createdAt: DateTime.now(),
    );
    _notes.insert(0, note);
    notifyListeners();
    return note;
  }

  void deleteNote(Note note) {
    final before = _notes.length;
    _notes.removeWhere((item) => item.id == note.id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }

  void restoreNote(Note note) {
    _notes.insert(0, note);
    notifyListeners();
  }
}
