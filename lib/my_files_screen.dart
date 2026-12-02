import 'package:flutter/material.dart';

class MyFilesScreen  extends StatefulWidget {
  const MyFilesScreen({super.key});

  @override
  State<MyFilesScreen> createState() => _MyFilesScreenState();
}

class _MyFilesScreenState extends State<MyFilesScreen> {
  final List<Map<String, String>> _downloadedFiles = [
    {
      'title': 'Biology 101',
      'teacher': 'Ms. Smith',
      'fileType': 'PDF',
      'size': '2.4 MB',
      'filePath': 'biology_101.pdf',
    },
    {
      'title': 'Mathematics Revision',
      'teacher': 'Mr. Johnson',
      'fileType': 'PPTX',
      'size': '5.1 MB',
      'filePath': 'math_revision.pptx',
    },
    {
      'title': 'Chemistry Notes',
      'teacher': 'Ms. Smith',
      'fileType': 'PDF',
      'size': '1.8 MB',
      'filePath': 'chemistry_notes.pdf',
    },
  ];

  //Delete function - remove a file
  void _deleteFile(int index) {
    setState(() {
      _downloadedFiles.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('File Deleted'), duration: Duration(seconds: 2),),);
  }

  void _openFile(Map<String, String> file) {
    print('Opening file: ${file['filePath']}');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Opening ${file['title']}...'),
      duration: const Duration(seconds: 2),),);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('My Files'),),
      body: _downloadedFiles.isEmpty ? _buildEmptyState() : _buildFileList(),
    );
  }

  //Empty State - Shows when no files was downloaded
  Widget _buildEmptyState() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.folder_off, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text('No Downloaded Files',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,),),
          const SizedBox(height: 10),
          const Text(
            'Download Subjects from the Search Screen to read them Offline.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey),),
        ]
    ),
    );
  }

  // File list
  Widget _buildFileList() {
    return ListView.builder(
      itemCount: _downloadedFiles.length,
      itemBuilder: (context, index) {
        final file = _downloadedFiles[index];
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
                Icons.insert_drive_file,
                color: Colors.purple,
              ),
            ),
            title: Text(
              file['title']!,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('by ${file['teacher']}'),
                Text(
                  '${file['fileType']} • ${file['size']}',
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
                  icon: const Icon(Icons.open_in_new, color: Colors.blue),
                  onPressed: () => _openFile(file),
                  tooltip: 'Open file',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDelete(index),
                  tooltip: 'Delete file',
                )
              ],
            ),
          ),
        );
      },
    );
  }

  // Delete Confirmation
  void _confirmDelete(int index){
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File?'),
        content: Text ('Remove "${_downloadedFiles[index]['title']}"?'),
        actions: [
          TextButton(
            onPressed: () {
              _deleteFile(index);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          )
        ]
      )
    );
  }
}
