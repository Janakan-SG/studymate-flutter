import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/study_subject.dart';
import '../state/study_controller.dart';
import 'subject_detail_screen.dart';

class SubjectSearchScreen extends StatefulWidget {
  const SubjectSearchScreen({super.key});

  @override
  State<SubjectSearchScreen> createState() => _SubjectSearchScreenState();
}

class _SubjectSearchScreenState extends State<SubjectSearchScreen> {
  final _titleController = TextEditingController();
  final _teacherIdController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _titleController.dispose();
    _teacherIdController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    if (_debounce?.isActive ?? false) return;
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _search();
    });
  }

  void _search() {
    context.read<StudyController>().searchSubjects(
      teacherId: _teacherIdController.text,
      titleQuery: _titleController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<StudyController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Search Subjects')),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      hintText: 'Search by subject title...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: _onSearchChanged,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _teacherIdController,
                          decoration: const InputDecoration(
                            hintText: 'Optional Teacher ID',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (controller.canUseCloud)
                        SizedBox(
                          width: 96,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _search,
                            child: const Text('Search'),
                          ),
                        )
                      else
                        SizedBox(
                          width: 96,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: null,
                            child: const Text('Offline'),
                          ),
                        ),
                    ],
                  ),
                  if (controller.cloudMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        controller.cloudMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
            if (controller.recentSearches.isNotEmpty &&
                controller.searchResults.isEmpty &&
                controller.searchError == null)
              _buildRecentSearches(controller),
            Expanded(child: _buildResults(controller)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSearches(StudyController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Recent searches',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: controller.recentSearches.length,
            itemBuilder: (context, index) {
              final recent = controller.recentSearches[index];
              return GestureDetector(
                onTap: () {
                  _titleController.text = recent.title;
                  _teacherIdController.text = recent.teacherId;
                  _search();
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6A4C93).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      recent.title,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6A4C93),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResults(StudyController controller) {
    if (controller.isSearching) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.searchError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(controller.searchError!),
            const SizedBox(height: 16),
            if (controller.canUseCloud)
              ElevatedButton(
                onPressed: _search,
                child: const Text('Try again'),
              ),
          ],
        ),
      );
    }
    if (controller.searchResults.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('No subjects found', style: TextStyle(fontSize: 16)),
            Text(
              'Try a different title or Teacher ID',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: controller.searchResults.length,
      itemBuilder: (context, index) {
        final subject = controller.searchResults[index];
        final alreadyDownloaded = controller.downloads.any(
          (d) => d.subject.id == subject.id,
        );
        return Card(
          child: ListTile(
            leading: const Icon(Icons.book, color: Color(0xFF6A4C93)),
            title: Text(
              subject.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('by ${subject.teacherName}'),
                if (subject.fileSizeBytes > 0)
                  Text(
                    subject.fileSizeDisplay,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
            trailing: alreadyDownloaded
                ? const Icon(Icons.check_circle, color: Colors.green)
                : const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SubjectDetailScreen(subject: subject),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
