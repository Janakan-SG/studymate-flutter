import 'dart:io';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:provider/provider.dart';

import '../data/local_store.dart';
import '../models/study_subject.dart';
import '../state/study_controller.dart';

class MyFilesScreen extends StatelessWidget {
  const MyFilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Files'),
      ),
      body: Consumer<StudyController>(
        builder: (context, controller, child) {
          final downloads = controller.downloads;

          if (downloads.isEmpty) {
            return _buildEmptyState();
          }

          return _buildFileList(controller, downloads);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.folder_off,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          const Text(
            'No downloaded files',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Download subjects from the search screen to read them offline.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileList(StudyController controller, List<DownloadedSubject> downloads) {
    return ListView.builder(
      itemCount: downloads.length,
      itemBuilder: (context, index) {
        // SAFETY CHECK: Make sure index is valid
        if (index < 0 || index >= downloads.length) {
          return const SizedBox.shrink();
        }

        final download = downloads[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getFileIcon(download.subject.fileType),
                color: Colors.purple,
              ),
            ),
            title: Text(
              download.subject.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('by ${download.subject.teacherName}'),
                Text(
                  '${download.subject.fileType} • ${download.subject.fileSizeDisplay}',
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
                  onPressed: () => _openFile(context, download),
                  tooltip: 'Open file',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDelete(context, controller, download),
                  tooltip: 'Delete file',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getFileIcon(String fileType) {
    switch (fileType.toUpperCase()) {
      case 'PDF':
        return Icons.picture_as_pdf;
      case 'PPT':
      case 'PPTX':
        return Icons.slideshow;
      case 'DOC':
      case 'DOCX':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  Future<void> _openFile(BuildContext context, DownloadedSubject download) async {
    final file = File(download.localFilePath);
    if (await file.exists()) {
      await OpenFilex.open(download.localFilePath);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('File not found on device'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, StudyController controller, DownloadedSubject download) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete file?'),
        content: Text('Remove "${download.subject.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await controller.removeDownload(download);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('File deleted'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}