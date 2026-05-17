import 'package:flutter/material.dart';
import '../db/note_database.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({Key? key}) : super(key: key);

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late Future<List<Map<String, dynamic>>> _notesFuture;

  @override
  void initState() {
    super.initState();
    _refreshNotes();
  }

  void _refreshNotes() {
    setState(() {
      _notesFuture = NoteDatabase.instance.getAllNotes();
    });
  }

  void _showNoteBottomSheet({Map<String, dynamic>? note}) {
    final titleController = TextEditingController(text: note?['title'] ?? '');
    final bodyController = TextEditingController(text: note?['body'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: bodyController,
              decoration: const InputDecoration(labelText: 'Body'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final noteData = {
                  'title': titleController.text,
                  'body': bodyController.text,
                  'createdAt': DateTime.now().toIso8601String(),
                };

                if (note == null) {
                  await NoteDatabase.instance.insertNote(noteData);
                } else {
                  noteData['id'] = note['id'] as dynamic;
                  await NoteDatabase.instance.updateNote(noteData);
                }

                if (mounted) Navigator.pop(context);
                _refreshNotes();
              },
              child: Text(note == null ? 'Add Note' : 'Update Note'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showOptionsDialog(Map<String, dynamic> note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Options'),
        content: const Text('Choose an action for this note.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showNoteBottomSheet(note: note);
            },
            child: const Text('Edit'),
          ),
          TextButton(
            onPressed: () async {
              await NoteDatabase.instance.deleteNote(note['id']);
              if (mounted) Navigator.pop(context);
              _refreshNotes();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _notesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No notes yet.'));
          }

          final notes = snapshot.data!;
          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return ListTile(
                title: Text(note['title']),
                subtitle: Text(note['body']),
                onLongPress: () => _showOptionsDialog(note),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNoteBottomSheet(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
