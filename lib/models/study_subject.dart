import 'package:cloud_firestore/cloud_firestore.dart';

class StudySubject {
  const StudySubject({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.title,
    required this.description,
    required this.fileUrl,
    required this.filePath,
    required this.fileType,
    required this.fileSizeBytes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String teacherId;
  final String teacherName;
  final String title;
  final String description;
  final String fileUrl;
  final String filePath;
  final String fileType;
  final int fileSizeBytes;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get fileSizeDisplay {
    if (fileSizeBytes >= 1024 * 1024) {
      return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (fileSizeBytes >= 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '$fileSizeBytes bytes';
  }

  bool get hasFile => fileUrl.isNotEmpty && filePath.isNotEmpty;

  factory StudySubject.fromFirestore(String id, Map<String, dynamic> data) {
    DateTime dateFrom(Object? value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return DateTime.fromMillisecondsSinceEpoch(0);
    }

    return StudySubject(
      id: id,
      teacherId: (data['teacherId'] as String?) ?? '',
      teacherName: (data['teacherName'] as String?) ?? 'Teacher',
      title: (data['title'] as String?) ?? 'Untitled subject',
      description: (data['description'] as String?) ?? '',
      fileUrl: (data['fileUrl'] as String?) ?? '',
      filePath: (data['filePath'] as String?) ?? '',
      fileType: (data['fileType'] as String?) ?? 'FILE',
      fileSizeBytes: (data['fileSizeBytes'] as num?)?.toInt() ?? 0,
      createdAt: dateFrom(data['createdAt']),
      updatedAt: dateFrom(data['updatedAt']),
    );
  }

  Map<String, dynamic> toLocalMap() => {
    'id': id,
    'teacherId': teacherId,
    'teacherName': teacherName,
    'title': title,
    'description': description,
    'fileUrl': fileUrl,
    'filePath': filePath,
    'fileType': fileType,
    'fileSizeBytes': fileSizeBytes,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory StudySubject.fromLocalMap(Map<String, dynamic> data) {
    return StudySubject(
      id: data['id'] as String,
      teacherId: data['teacherId'] as String? ?? '',
      teacherName: data['teacherName'] as String? ?? 'Teacher',
      title: data['title'] as String? ?? 'Untitled subject',
      description: data['description'] as String? ?? '',
      fileUrl: data['fileUrl'] as String? ?? '',
      filePath: data['filePath'] as String? ?? '',
      fileType: data['fileType'] as String? ?? 'FILE',
      fileSizeBytes: data['fileSizeBytes'] as int? ?? 0,
      createdAt:
      DateTime.tryParse(data['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
      DateTime.tryParse(data['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class DownloadedSubject {
  const DownloadedSubject({
    required this.subject,
    required this.localFilePath,
    required this.downloadedAt,
  });

  final StudySubject subject;
  final String localFilePath;
  final DateTime downloadedAt;

  Map<String, dynamic> toMap() => {
    'subject': subject.toLocalMap(),
    'localFilePath': localFilePath,
    'downloadedAt': downloadedAt.toIso8601String(),
  };

  factory DownloadedSubject.fromMap(Map<String, dynamic> data) {
    return DownloadedSubject(
      subject: StudySubject.fromLocalMap(
        Map<String, dynamic>.from(data['subject'] as Map),
      ),
      localFilePath: data['localFilePath'] as String,
      downloadedAt:
      DateTime.tryParse(data['downloadedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class TeacherProfile {
  const TeacherProfile({
    required this.teacherId,
    required this.name,
    required this.subjectArea,
  });

  final String teacherId;
  final String name;
  final String subjectArea;
}