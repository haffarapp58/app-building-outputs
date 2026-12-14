import 'package:flutter/widgets.dart';

class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  String title;
  String body;
  final DateTime createdAt;
}

class NotesStore extends ChangeNotifier {
  NotesStore() {
    _seed();
  }

  final List<Note> _notes = [];
  int _nextId = 0;

  List<Note> get notes => List.unmodifiable(_notes);

  void _seed() {
    _notes.addAll([
      Note(
        id: '${_nextId++}',
        title: 'Welcome to Notes',
        body: 'Tap the + button to create your first note. '
            'Everything is stored in memory for this session.',
        createdAt: DateTime.now(),
      ),
      Note(
        id: '${_nextId++}',
        title: 'Shopping list',
        body: 'Milk, eggs, bread, coffee.',
        createdAt: DateTime.now(),
      ),
    ]);
  }

  void addNote({required String title, required String body}) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty && body.trim().isEmpty) return;
    _notes.insert(
      0,
      Note(
        id: '${_nextId++}',
        title: trimmedTitle.isEmpty ? 'Untitled note' : trimmedTitle,
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateNote(String id, {required String title, required String body}) {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return;
    final trimmedTitle = title.trim();
    _notes[index]
      ..title = trimmedTitle.isEmpty ? 'Untitled note' : trimmedTitle
      ..body = body.trim();
    notifyListeners();
  }

  void deleteNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }
}

class NotesScope extends InheritedNotifier<NotesStore> {
  const NotesScope({
    super.key,
    required NotesStore store,
    required super.child,
  }) : super(notifier: store);

  static NotesStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'No NotesScope found in context');
    return scope!.notifier!;
  }
}
