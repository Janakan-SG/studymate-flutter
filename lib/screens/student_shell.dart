import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/study_controller.dart';
import 'my_files_screen.dart';
import 'study_notes_screen.dart';
import 'study_tasks_screen.dart';
import 'subject_search_screen.dart';

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const SubjectSearchScreen(),    // index 0 - Subjects
    const MyFilesScreen(),          // index 1 - My Files
    const StudyTasksScreen(),       // index 2 - Tasks
    const StudyNotesScreen(),       // index 3 - Notes
  ];

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<StudyController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        automaticallyImplyLeading: false,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Subjects'),
          BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'My Files'),
          BottomNavigationBarItem(icon: Icon(Icons.checklist), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.note), label: 'Notes'),
        ],
      ),
      floatingActionButton: _selectedIndex == 3
          ? FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add note - Coming Soon')),
          );
        },
        child: const Icon(Icons.add),
      )
          : null,
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF6A4C93)),
              child: Text('StudyMate', style: TextStyle(color: Colors.white, fontSize: 20)),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign out of student mode'),
              onTap: () {
                final controller = context.read<StudyController>();
                controller.studentMode = false;
                controller.notifyListeners();
              },
            ),
          ],
        ),
      ),
    );
  }
}