import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'state/study_controller.dart';

class StudyMateApp extends StatelessWidget {
  const StudyMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme().light,
      home: const AppRouter(),
    );
  }
}

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<StudyController>();
    return const WelcomeScreenInline();
  }
}

class WelcomeScreenInline extends StatelessWidget {
  const WelcomeScreenInline({super.key});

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
              onPressed: () {
                final controller = context.read<StudyController>();
                controller.studentMode = true;
                controller.notifyListeners();
              },
              child: const Text('Start as Student'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                // Teacher login coming in next step
              },
              child: const Text('Teacher Access'),
            ),
          ],
        ),
      ),
    );
  }
}