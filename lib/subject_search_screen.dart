import 'package:flutter/material.dart';

class SubjectSearchScreen extends StatelessWidget{
  const SubjectSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Subjects'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children:[
            // search for Title Field
            TextField(
              decoration: const InputDecoration( hintText: 'Search by Subject Title...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder(),),
            ),
            const SizedBox(height: 12),

            // Teacher's ID Field
            TextField(
              decoration: const InputDecoration(hintText: 'Teacher ID (e.g. T-101) ', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder(),),
            ),
            const SizedBox(height:16),

            // Search Button
            SizedBox(
              width: double.infinity, height:48,child: ElevatedButton( onPressed:(){print('Search button tapped');}, child: const Text('Search'), ),
            ),
            const SizedBox(height:20),

            // Search button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  print('Search button tapped');
                },
                child: const Text('Search'),
              ),
            ),
            const SizedBox(height: 20),

            Expanded(child: _buildSubjectList()),
          ]
        )
      )
    );
  }

  Widget _buildSubjectList(){
    // Mock data - we'll replace this with Firebase data later
    final subjects = [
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
    ];

    if (subjects.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('No subjects found'),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.book, color: Colors.purple),
            title: Text(
              subject['title'] as String,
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
    );
  }
}