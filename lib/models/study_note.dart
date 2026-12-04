class StudyNote {
  const StudyNote({
    required this.id,
    required this.title,
    required this.body,
    this.subjectId,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final String? subjectId;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'body': body,
    'subjectId': subjectId,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory StudyNote.fromMap(Map<String, dynamic> data) {
    return StudyNote(
      id: data['id'] as String,
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      subjectId: data['subjectId'] as String?,
      updatedAt:
          DateTime.tryParse(data['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
