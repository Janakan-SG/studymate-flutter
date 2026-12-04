import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/study_task.dart';
import '../state/study_controller.dart';

class StudyTasksScreen extends StatefulWidget {
  const StudyTasksScreen({super.key});

  @override
  State<StudyTasksScreen> createState() => _StudyTasksScreenState();
}

class _StudyTasksScreenState extends State<StudyTasksScreen> {
  final _titleController = TextEditingController();
  DateTime? _dueDate;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  // CREATE: Add a new task
  Future<void> _addTask() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a task title'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await context.read<StudyController>().saveTask(
      id: null,
      title: _titleController.text.trim(),
      dueDate: _dueDate,
    );

    _clearControllers();
    if (mounted) Navigator.pop(context);
  }

  // UPDATE: Edit an existing task
  Future<void> _updateTask(StudyTask task) async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a task title'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await context.read<StudyController>().saveTask(
      id: task.id,
      title: _titleController.text.trim(),
      dueDate: _dueDate,
      isDone: task.isDone,
    );

    _clearControllers();
    _dueDate = null;
    if (mounted) Navigator.pop(context);
  }

  // DELETE: Remove a task
  Future<void> _deleteTask(String id) async {
    await context.read<StudyController>().deleteTask(id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task deleted'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Toggle task completion
  Future<void> _toggleTask(StudyTask task) async {
    await context.read<StudyController>().toggleTask(task);
  }

  // Clear form fields
  void _clearControllers() {
    _titleController.clear();
    _dueDate = null;
  }

  // Format date for display
  String _formatDate(DateTime? date) {
    if (date == null) return 'No due date';
    return '${date.day}/${date.month}/${date.year}';
  }

  // Show add/edit form in a bottom sheet
  void _showTaskForm({StudyTask? task}) {
    _titleController.text = task?.title ?? '';
    _dueDate = task?.dueDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

        return Padding(
          padding: EdgeInsets.only(
            bottom: keyboardHeight + 20,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  task == null ? 'Add Task' : 'Edit Task',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    hintText: 'Task title',
                    prefixIcon: Icon(Icons.title),
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                StatefulBuilder(
                  builder: (context, setTileState) {
                    Future<void> pickDate() async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _dueDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (picked == null || !mounted) return;
                      setState(() => _dueDate = picked);
                      setTileState(() {});
                    }

                    return ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Due date'),
                      subtitle: Text(_formatDate(_dueDate)),
                      trailing: _dueDate == null
                          ? IconButton(
                              tooltip: 'Pick a due date',
                              icon: const Icon(Icons.calendar_month),
                              onPressed: pickDate,
                            )
                          : IconButton(
                              tooltip: 'Clear due date',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() => _dueDate = null);
                                setTileState(() {});
                              },
                            ),
                      onTap: pickDate,
                    );
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          _clearControllers();
                          Navigator.pop(context);
                        },
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: task == null
                            ? _addTask
                            : () => _updateTask(task),
                        child: Text(task == null ? 'Add' : 'Save'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StudyController>(
      builder: (context, controller, child) {
        return Scaffold(
          body: controller.tasks.isEmpty
              ? _buildEmptyState()
              : _buildTasksList(controller.tasks),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showTaskForm(),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.checklist_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'No tasks yet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tap the + button to create your first task.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksList(List<StudyTask> tasks) {
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Dismissible(
          key: ValueKey(task.id),
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) => _deleteTask(task.id),
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: Checkbox(
                value: task.isDone,
                onChanged: (_) => _toggleTask(task),
              ),
              title: Text(
                task.title,
                style: TextStyle(
                  decoration: task.isDone ? TextDecoration.lineThrough : null,
                  color: task.isDone ? Colors.grey : null,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: task.dueDate != null
                  ? Text('Due: ${_formatDate(task.dueDate)}')
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showTaskForm(task: task),
                    tooltip: 'Edit task',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteTask(task.id),
                    tooltip: 'Delete task',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
