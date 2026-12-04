class StudyTask {
  const StudyTask({
    required this.id,
    required this.title,
    this.dueDate,
    this.isDone = false,
  });

  final String id;
  final String title;
  final DateTime? dueDate;
  final bool isDone;

  StudyTask copyWith({
    String? id,
    String? title,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? isDone,
  }) {
    return StudyTask(
      id: id ?? this.id,
      title: title ?? this.title,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'dueDate': dueDate?.toIso8601String(),
    'isDone': isDone,
  };

  factory StudyTask.fromMap(Map<String, dynamic> data) {
    return StudyTask(
      id: data['id'] as String,
      title: data['title'] as String? ?? '',
      dueDate: data['dueDate'] != null
          ? DateTime.tryParse(data['dueDate'] as String)
          : null,
      isDone: (data['isDone'] as bool?) ?? false,
    );
  }
}
