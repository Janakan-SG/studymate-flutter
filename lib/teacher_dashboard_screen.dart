import 'dart:io';
import 'package:flutter/material.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  // Mock teacher subjects - in later steps this comes from Firebase
  final List<Map<String, String>> _subjects = [
    {
      'id': '1',
      'title': 'Biology 101',
      'teacherName': 'Ms. Smith',
      'description': 'Introduction to cell biology and genetics',
      'fileType': 'PDF',
      'size': '2.4 MB',
    },
    {
      'id': '2',
      'title': 'Mathematics Revision',
      'teacherName': 'Mr. Johnson',
      'description': 'Algebra, calculus, and geometry review',
      'fileType': 'PPTX',
      'size': '5.1 MB',
    },
  ];

  // Controllers for add/edit form
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  Map<String, String>? _editingSubject;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // CREATE: Add a new subject
  void _addSubject() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a subject title'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _subjects.add({
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'title': _titleController.text.trim(),
        'teacherName': 'Current Teacher',
        'description': _descriptionController.text.trim(),
        'fileType': 'PDF',
        'size': '2.4 MB',
      });
    });

    _clearForm();
    Navigator.pop(context);
  }

  // UPDATE: Edit an existing subject
  void _updateSubject() {
    if (_editingSubject == null) return;
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a subject title'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _editingSubject!['title'] = _titleController.text.trim();
      _editingSubject!['description'] = _descriptionController.text.trim();
    });

    _clearForm();
    _editingSubject = null;
    Navigator.pop(context);
  }

  // DELETE: Remove a subject
  void _deleteSubject(String id) {
    setState(() {
      _subjects.removeWhere((s) => s['id'] == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Subject deleted'),
        backgroundColor: Colors.red,
      ),
    );
  }

  // Clear form fields
  void _clearForm() {
    _titleController.clear();
    _descriptionController.clear();
    _editingSubject = null;
  }

  // Pick a file - placeholder for Firebase integration
  Future<void> _pickFile() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('File picker will be added with Firebase integration'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Show add/edit form in a dialog
  void _showSubjectForm({Map<String, String>? subject}) {
    _editingSubject = subject;
    _titleController.text = subject?['title'] ?? '';
    _descriptionController.text = subject?['description'] ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(subject == null ? 'Add Subject' : 'Edit Subject'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Subject title',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  hintText: 'Description',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              const Text('File selection will be available with Firebase integration'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _clearForm();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: subject == null ? _addSubject : _updateSubject,
            child: Text(subject == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pop(context);
            },
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: _subjects.isEmpty
          ? _buildEmptyState()
          : _buildSubjectsList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSubjectForm(),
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
            Icons.school,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          const Text(
            'No subjects yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tap the + button to add your first subject.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectsList() {
    return ListView.builder(
      itemCount: _subjects.length,
      itemBuilder: (context, index) {
        final subject = _subjects[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.book,
                color: Colors.purple,
              ),
            ),
            title: Text(
              subject['title']!,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('by ${subject['teacherName']}'),
                Text(
                  subject['description']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  '${subject['fileType']} • ${subject['size']}',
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
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showSubjectForm(subject: subject),
                  tooltip: 'Edit subject',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteSubject(subject['id']!),
                  tooltip: 'Delete subject',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}