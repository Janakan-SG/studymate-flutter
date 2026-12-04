import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/study_controller.dart';
import 'teacher_login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/app_logo.png', width: 120, height: 120),
            const SizedBox(height: 20),
            const Text(
              'StudyMate',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Welcome to your study companion',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                final controller = context.read<StudyController>();
                await controller.enterAsStudent();
              },
              child: const Text('Start as Student'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TeacherLoginScreen()),
                );
              },
              child: const Text('Teacher Access'),
            ),
          ],
        ),
      ),
    );
  }
}
