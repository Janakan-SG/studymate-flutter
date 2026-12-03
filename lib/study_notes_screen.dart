import 'package:flutter/material.dart';

class StudyNote{
  final String id;
  String title;
  String body;
  final DateTime createdAt;
  DateTime updatedAt;

  StudyNote({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt
  });
}

class StudyNotesScreen extends StatefulWidget{
  const StudyNotesScreen({super.key});

  @override
  State<StudyNotesScreen> createState() => _StudyNotesScreenState();
}

class _StudyNotesScreenState extends State<StudyNotesScreen> {
  // Notes lists

  final List<StudyNote> _notes = [
    StudyNote(
      id: '1',
      title: 'Biology Chapter 1',
      body: 'Cell structure: nucleus, mitochondria, cytoplasm...',
      createdAt: DateTime(2026, 11, 15),
      updatedAt: DateTime(2026, 11, 15),
    ),
    StudyNote(
      id: '2',
      title: 'Math Formulas',
      body: 'Quadratic formula: x = (-b ± √(b²-4ac)) / 2a',
      createdAt: DateTime(2026, 11, 16),
      updatedAt: DateTime(2026, 11, 16),
    ),
  ];

  // Add or edit form Controllers
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  StudyNote? _editingNote;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  // Create a note
  void _addNote() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a title'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _notes.add(StudyNote(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    });

    _clearControllers();
    Navigator.pop(context);
  }

  // Update or Edit the note
  void _updateNote() {
    if (_editingNote == null) return;
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a title'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _editingNote!.title = _titleController.text.trim();
      _editingNote!.body = _bodyController.text.trim();
      _editingNote!.updatedAt = DateTime.now();
    });

    _clearControllers();
    _editingNote = null;
    Navigator.pop(context);
  }

  // Delete Note
  void _deleteNote(String id) {
    setState(() {
      _notes.removeWhere((note) => note.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Note deleted'),
        backgroundColor: Colors.red,
      ),
    );
  }

  // Clear Field
  void _clearControllers() {
    _titleController.clear();
    _bodyController.clear();
  }

  // Navigation Edit/add
  void _showNoteForm({StudyNote? note}) {
    _editingNote = note;
    _titleController.text = note?.title ?? '';
    _bodyController.text = note?.body ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 16,
          left: 16,
          right: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              note == null ? 'Add Note' : 'Edit Note',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Note title',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bodyController,
              decoration: const InputDecoration(
                hintText: 'Write your notes...',
                prefixIcon: Icon(Icons.note_add),
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    _clearControllers();
                    _editingNote = null;
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: note == null ? _addNote : _updateNote,
                  child: Text(note == null ? 'Add' : 'Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Date format display
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Notes'),
      ),
      body: _notes.isEmpty
          ? _buildEmptyState()
          : _buildNotesList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNoteForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.note_outlined,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          const Text(
            'No notes yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tap the + button to create your first note.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesList() {
    return ListView.builder(
      itemCount: _notes.length,
      itemBuilder: (context, index) {
        final note = _notes[index];
        return Dismissible(
          key: Key(note.id),
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) => _deleteNote(note.id),
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.note, color: Colors.purple),
              title: Text(
                note.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(note.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    'Updated: ${_formatDate(note.updatedAt)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // EDIT button
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showNoteForm(note: note),
                    tooltip: 'Edit note',
                  ),
                  // DELETE button
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteNote(note.id),
                    tooltip: 'Delete note',
                  ),
                ],
              ),
              onTap: () => _showNoteForm(note: note),
            ),
          ),
        );
      },
    );
  }
}