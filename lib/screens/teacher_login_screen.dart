import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/study_controller.dart';

/// Diagonal lavender-to-purple gradient used by the auth cards.
const _cardGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFBAB4C8), Color(0xFF6A4C93), Color(0xFF4B2F7B)],
  stops: [0.0, 0.55, 1.0],
);

/// Light lilac used for the primary buttons inside the cards.
const _softLilac = Color(0xFFDCBBE9);

class TeacherLoginScreen extends StatefulWidget {
  const TeacherLoginScreen({super.key});

  @override
  State<TeacherLoginScreen> createState() => _TeacherLoginScreenState();
}

class _TeacherLoginScreenState extends State<TeacherLoginScreen> {
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();

  // Registration form controllers
  final _regNameController = TextEditingController();
  final _regSubjectController = TextEditingController();
  final _regPasswordController = TextEditingController();
  final _regSchoolCodeController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    _regNameController.dispose();
    _regSubjectController.dispose();
    _regPasswordController.dispose();
    _regSchoolCodeController.dispose();
    super.dispose();
  }

  /// Removes Dart's internal prefixes so the snackbar shows a clean message.
  String _friendlyError(Object error) {
    var text = error.toString();
    for (final prefix in [
      'Bad state: ',
      'Exception: ',
      'Invalid argument(s): ',
    ]) {
      if (text.startsWith(prefix)) {
        text = text.substring(prefix.length);
        break;
      }
    }
    return text;
  }

  Future<void> _login() async {
    if (_idController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your Teacher ID'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter password'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      await context.read<StudyController>().loginTeacher(
        teacherId: _idController.text,
        password: _passwordController.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_friendlyError(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Register via popup dialog
  Future<void> _register() async {
    if (_regNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_regSubjectController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter subject area'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_regPasswordController.text.trim().isEmpty ||
        _regPasswordController.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 6 characters'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_regSchoolCodeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter school code'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final teacherId = await context.read<StudyController>().registerTeacher(
        name: _regNameController.text,
        subjectArea: _regSubjectController.text,
        password: _regPasswordController.text,
        schoolCode: _regSchoolCodeController.text,
      );
      if (!mounted) return;

      // Close the registration popup and stay on the login screen.
      Navigator.pop(context);

      // Prefill the new Teacher ID so the teacher only types the password.
      _idController.text = teacherId;
      _passwordController.clear();
      _regNameController.clear();
      _regSubjectController.clear();
      _regPasswordController.clear();
      _regSchoolCodeController.clear();

      // Show the generated Teacher ID so it can be copied and saved.
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Registration successful'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Save this Teacher ID. You will use it, with your password, '
                'to sign in next time.',
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F0FA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFDDD6E8)),
                ),
                child: SelectableText(
                  teacherId,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: Color(0xFF6A4C93),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: teacherId));
                if (!dialogContext.mounted) return;
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text('Teacher ID copied.')),
                );
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Continue to Sign In'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_friendlyError(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Show registration popup dialog
  void _showRegisterDialog() {
    var obscureRegPassword = true;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            decoration: BoxDecoration(
              gradient: _cardGradient,
              borderRadius: BorderRadius.circular(28),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/app_logo.png',
                    width: 72,
                    height: 72,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'StudyMate',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _AuthField(
                    controller: _regNameController,
                    hint: 'Full Name',
                    icon: Icons.person,
                  ),
                  const SizedBox(height: 14),
                  _AuthField(
                    controller: _regPasswordController,
                    hint: 'Password',
                    icon: Icons.lock,
                    obscure: obscureRegPassword,
                    onToggleObscure: () => setDialogState(
                      () => obscureRegPassword = !obscureRegPassword,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _AuthField(
                    controller: _regSubjectController,
                    hint: 'Subject area',
                    icon: Icons.menu_book,
                  ),
                  const SizedBox(height: 14),
                  _AuthField(
                    controller: _regSchoolCodeController,
                    hint: 'School Code',
                    icon: Icons.school,
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 136,
                        height: 44,
                        child: FilledButton(
                          onPressed: _register,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE7C5F0),
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Register',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5ECF3),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 64,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/app_logo.png',
                    width: 100,
                    height: 100,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'StudyMate',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Enter your Teacher ID and Password',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15.5, color: Color(0xFF9E93AA)),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
                    decoration: BoxDecoration(
                      gradient: _cardGradient,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        _AuthField(
                          controller: _idController,
                          hint: 'Teacher ID  (Eg. T-1042)',
                          icon: Icons.person,
                        ),
                        const SizedBox(height: 16),
                        _AuthField(
                          controller: _passwordController,
                          hint: 'Password',
                          icon: Icons.lock,
                          obscure: _obscurePassword,
                          onToggleObscure: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton(
                            onPressed: _login,
                            style: FilledButton.styleFrom(
                              backgroundColor: _softLilac,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'SIGN IN',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Don't have an account?  ",
                              style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFFEFE7F6),
                              ),
                            ),
                            GestureDetector(
                              onTap: _showRegisterDialog,
                              child: const Text(
                                'Register',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _softLilac,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF2B2B2B),
                    ),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text(
                      'Back to Welcome',
                      style: TextStyle(fontSize: 15.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// White rounded input used inside the gradient auth cards.
class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.onToggleObscure,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final VoidCallback? onToggleObscure;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );

    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(fontSize: 15, color: Color(0xFF2B2B2B)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 15, color: Color(0xFF9C93A8)),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, size: 20, color: Colors.black),
        suffixIcon: onToggleObscure == null
            ? null
            : IconButton(
                onPressed: onToggleObscure,
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: Colors.black,
                ),
              ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF8E6BB8), width: 1.4),
        ),
      ),
    );
  }
}
