import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'models/teacher_profile.dart';
import 'screens/student_shell.dart';
import 'screens/teacher_dashboard_screen.dart';
import 'screens/welcome_screen.dart';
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
    if (controller.currentTeacher != null) {
      return TeacherDashboardScreen(teacher: controller.currentTeacher!);
    }
    if (controller.studentMode) {
      return const StudentShell();
    }
    return const WelcomeScreen();
  }
}
