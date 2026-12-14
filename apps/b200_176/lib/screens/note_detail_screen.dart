import 'package:flutter/material.dart';

import '../models/note.dart';
import '../state/notes_controller.dart';

class NoteDetailScreen extends StatelessWidget {
  const NoteDetailScreen({
    super.key,
    required this.controller,
    required this.note,
  });

  final NotesController controller;
  final Note note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = MaterialLocalizations.of(context).formatMediumDate(
      note.createdAt,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note'),
        actions: [
          IconButton(
            tooltip: 'Delete note',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              controller.deleteNote(note);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(note.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            date,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Divider(height: 32),
          Text(
            note.body.isEmpty ? 'No additional text' : note.body,
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
