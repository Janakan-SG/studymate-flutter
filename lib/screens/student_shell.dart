import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../state/study_controller.dart';
import 'my_files_screen.dart';
import 'study_notes_screen.dart';
import 'study_tasks_screen.dart';
import 'subject_search_screen.dart';

/// One entry in the student bottom navigation bar.
class _TabSpec {
  const _TabSpec({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.page,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Widget page;
}

const _tabs = <_TabSpec>[
  _TabSpec(
    label: 'Subjects',
    subtitle: 'subjects',
    icon: Icons.search_rounded,
    page: SubjectSearchScreen(),
  ),
  _TabSpec(
    label: 'My Files',
    subtitle: 'my files',
    icon: Icons.folder_open_rounded,
    page: MyFilesScreen(),
  ),
  _TabSpec(
    label: 'Tasks',
    subtitle: 'tasks',
    icon: Icons.checklist_rounded,
    page: StudyTasksScreen(),
  ),
  _TabSpec(
    label: 'Notes',
    subtitle: 'notes',
    icon: Icons.note_alt_outlined,
    page: StudyNotesScreen(),
  ),
];

/// Shared gradient for the header card and the floating navigation bar.
const _shellGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFC0B8CE), Color(0xFF8A6BB2), Color(0xFF6A4C93)],
  stops: [0.0, 0.5, 1.0],
);

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tab = _tabs[_selectedIndex];

    return Scaffold(
      backgroundColor: AppTheme.brandBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _ShellHeader(
              title: 'Student Dashboard',
              subtitle: tab.subtitle,
              onLogout: () => context.read<StudyController>().exitStudentMode(),
            ),
            Expanded(child: tab.page),
          ],
        ),
      ),
      bottomNavigationBar: _StudentNavBar(
        selectedIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: AppTheme.brandPurple),
              child: Text(
                'StudyMate',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign out of student mode'),
              onTap: () {
                final controller = context.read<StudyController>();
                controller.exitStudentMode();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Logo beside a purple rounded card holding the screen title.
class _ShellHeader extends StatelessWidget {
  const _ShellHeader({
    required this.title,
    required this.subtitle,
    required this.onLogout,
  });

  final String title;
  final String subtitle;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          Image.asset('assets/images/app_logo.png', width: 46, height: 46),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 58,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                gradient: _shellGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sign out of student mode',
                    onPressed: onLogout,
                    icon: const Icon(
                      Icons.logout,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating rounded navigation bar; the selected tab gets a white tile
/// with a black icon and label.
class _StudentNavBar extends StatelessWidget {
  const _StudentNavBar({required this.selectedIndex, required this.onTap});

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          gradient: _shellGradient,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            for (int i = 0; i < _tabs.length; i++)
              Expanded(
                child: _NavItem(
                  tab: _tabs[i],
                  selected: i == selectedIndex,
                  onTap: () => onTap(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final _TabSpec tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: selected
                  ? BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    )
                  : null,
              child: Icon(
                tab.icon,
                size: 22,
                color: selected ? Colors.black : Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tab.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.black : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
