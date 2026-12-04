import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:open_filex/open_filex.dart';

import '../models/study_subject.dart';
import '../state/study_controller.dart';

class SubjectDetailScreen extends StatelessWidget {
  final StudySubject subject;

  const SubjectDetailScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<StudyController>();
    final alreadyDownloaded = controller.downloads.any(
      (d) => d.subject.id == subject.id,
    );

    return Scaffold(
      appBar: AppBar(title: Text(subject.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.book, size: 64, color: Color(0xFF6A4C93)),
            const SizedBox(height: 16),
            Text(
              subject.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'by ${subject.teacherName}',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              subject.description.isEmpty
                  ? 'No description.'
                  : subject.description,
            ),
            const SizedBox(height: 24),
            if (subject.fileSizeBytes > 0)
              Row(
                children: [
                  const Icon(Icons.description, size: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    subject.fileType,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const Spacer(),
                  Text(
                    subject.fileSizeDisplay,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: alreadyDownloaded
                  ? ElevatedButton.icon(
                      onPressed: () {
                        final download = controller.downloads.firstWhere(
                          (d) => d.subject.id == subject.id,
                        );
                        OpenFilex.open(download.localFilePath);
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open downloaded file'),
                    )
                  : (controller.canUseCloud
                        ? ElevatedButton.icon(
                            onPressed: controller.downloadProgress == null
                                ? () {
                                    context
                                        .read<StudyController>()
                                        .downloadSubject(subject);
                                  }
                                : null,
                            icon: controller.downloadProgress == null
                                ? const Icon(Icons.download)
                                : const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                            label: Text(
                              controller.downloadProgress == null
                                  ? 'Download'
                                  : 'Downloading...',
                            ),
                          )
                        : OutlinedButton(
                            onPressed: null,
                            child: const Text('Download (offline mode)'),
                          )),
            ),
            if (controller.downloadProgress != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: LinearProgressIndicator(
                  value: controller.downloadProgress,
                ),
              ),
            const SizedBox(height: 16),
            if (controller.cloudMessage != null)
              Text(
                controller.cloudMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
          ],
        ),
      ),
    );
  }
}
