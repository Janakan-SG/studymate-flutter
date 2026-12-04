import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/teacher_profile.dart';
import '../state/study_controller.dart';

class TeacherDashboardScreen extends StatelessWidget {
  final TeacherProfile teacher;

  const TeacherDashboardScreen({super.key, required this.teacher});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<StudyController>().logoutTeacher();
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school, size: 80, color: Color(0xFF6A4C93)),
            const SizedBox(height: 20),
            Text(
              'Welcome, ${teacher.name}!',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Teacher ID: ${teacher.teacherId}',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              'Subject: ${teacher.subjectArea}',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            const Text('Subject management - Coming Soon'),
          ],
        ),
      ),
    );
  }
}