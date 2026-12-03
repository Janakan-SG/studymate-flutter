import 'package:flutter/material.dart';
import 'my_files_screen.dart';
import 'study_notes_screen.dart';

class SubjectSearchScreen extends StatefulWidget {
  const SubjectSearchScreen({super.key});

  @override
  State<SubjectSearchScreen> createState() => _SubjectSearchScreenState();
}

class _SubjectSearchScreenState extends State<SubjectSearchScreen> {
  // Controllers to read text from the input fields
  final _titleController = TextEditingController();
  final _teacherIdController = TextEditingController();

  // Error message state
  String? _errorMessage;

  // Mock data - in later steps this comes from Firebase
  final List<Map<String, String>> _allSubjects = [
    {
      'title': 'Biology 101',
      'teacher': 'Ms. Smith',
      'fileType': 'PDF',
      'size': '2.4 MB',
    },
    {
      'title': 'Mathematics Revision',
      'teacher': 'Mr. Johnson',
      'fileType': 'PPTX',
      'size': '5.1 MB',
    },
    {
      'title': 'Chemistry Notes',
      'teacher': 'Ms. Smith',
      'fileType': 'PDF',
      'size': '1.8 MB',
    },
    {
      'title': 'Physics Fundamentals',
      'teacher': 'Dr. Brown',
      'fileType': 'DOCX',
      'size': '3.2 MB',
    },
    {
      'title': 'English Literature',
      'teacher': 'Ms. Davis',
      'fileType': 'PDF',
      'size': '1.1 MB',
    },
  ];

  // Filtered results based on search
  List<Map<String, String>> _filteredResults = [];

  @override
  void dispose() {
    // Clean up controllers when the screen is closed
    _titleController.dispose();
    _teacherIdController.dispose();
    super.dispose();
  }

  // Validation function - this is where we check user input
  void _search() {
    final title = _titleController.text.trim();
    final teacherId = _teacherIdController.text.trim();

    // VALIDATION: Check if both fields are empty
    if (title.isEmpty && teacherId.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a subject title or Teacher ID to search.';
        _filteredResults = [];
      });
      return;
    }

    // Validation passed - clear error
    setState(() {
      _errorMessage = null;

      // FILTER: Show only subjects matching the title search
      _filteredResults = _allSubjects.where((subject) {
        final subjectTitle = subject['title']!;
        return title.isEmpty ||
            subjectTitle.toLowerCase().contains(title.toLowerCase());
      }).toList();
    });

    print('Search: title="$title", teacherId="$teacherId"');
    print('Results found: ${_filteredResults.length}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Subjects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder),
            onPressed: (){
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MyFilesScreen(),
                ),
              );
            },
            tooltip: 'My Files',
          ),
          IconButton(
            icon: const Icon(Icons.note),
            onPressed:(){
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:(_) => const StudyNotesScreen(),
                )
              );
            }
          )
        ]
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search title field
            TextField(
              controller: _titleController,  // CONNECT CONTROLLER
              decoration: const InputDecoration(
                hintText: 'Search by subject title...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Optional Teacher ID field
            TextField(
              controller: _teacherIdController,  // CONNECT CONTROLLER
              decoration: const InputDecoration(
                hintText: 'Optional Teacher ID (e.g. T-101)',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // ERROR MESSAGE - shows when validation fails
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  border: Border.all(color: Colors.red.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                ),
              )
            else
              const SizedBox.shrink(),

            const SizedBox(height: 16),

            // Search button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _search,
                child: const Text('Search'),
              ),
            ),
            const SizedBox(height: 20),

            // Results section header
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Results (${_filteredResults.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Results list or empty state
            Expanded(
              child: _filteredResults.isEmpty && _errorMessage == null
                  ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 64, color: Colors.grey),
                    SizedBox(height: 12),
                    Text('No subjects found'),
                    Text(
                      'Try a different search term',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: _filteredResults.length,
                itemBuilder: (context, index) {
                  final subject = _filteredResults[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.book, color: Colors.purple),
                      title: Text(
                        subject['title']!,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'by ${subject['teacher']} • ${subject['fileType']} • ${subject['size']}',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        print('Tapped on ${subject['title']}');
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}