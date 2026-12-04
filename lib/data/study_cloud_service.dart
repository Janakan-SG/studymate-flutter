import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_config.dart';
import '../models/study_subject.dart';
import '../models/teacher_profile.dart';

/// All online data lives in Supabase:
///  - Auth        -> teacher accounts (Teacher ID is turned into an email)
///  - Postgres    -> teachers + subjects tables
///  - Storage     -> uploaded study files
class StudyCloudService {
  StudyCloudService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  static const maxFileSizeBytes = 20 * 1024 * 1024;
  static const allowedExtensions = {'pdf', 'ppt', 'pptx', 'doc', 'docx'};

  static const _emailDomain = '@studymate.app';

  final SupabaseClient _client;

  SupabaseClient get client => _client;

  /// Supabase Auth needs an email, so a Teacher ID becomes a stable one:
  /// "T-4821" -> "t4821@studymate.app".
  String _authEmailFor(String teacherId) {
    final authId = teacherId.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    return '$authId$_emailDomain';
  }

  String _friendlyAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('already registered') ||
        lower.contains('already been registered')) {
      return 'That account already exists. Please sign in instead.';
    }
    if (lower.contains('invalid login credentials')) {
      return 'Incorrect Teacher ID or password.';
    }
    return message;
  }

  Future<void> enterAsStudent() async {
    // Students browse public data; no account is required.
    if (_client.auth.currentUser != null) {
      await _client.auth.signOut();
    }
  }

  Future<String> registerTeacher({
    required String name,
    required String subjectArea,
    required String password,
    required String schoolCode,
  }) async {
    final cleanName = name.trim();
    final cleanSubject = subjectArea.trim();
    final cleanSchoolCode = schoolCode.trim().toUpperCase();

    if (cleanName.isEmpty ||
        cleanSubject.isEmpty ||
        password.isEmpty ||
        cleanSchoolCode.isEmpty) {
      throw ArgumentError('All fields are required.');
    }
    if (password.length < 6) {
      throw ArgumentError('Password must be at least 6 characters.');
    }

    final teacherId =
        'T-${1000 + DateTime.now().millisecondsSinceEpoch % 9000}';

    try {
      // Start from a clean session so registration never inherits an old one.
      if (_client.auth.currentUser != null) {
        await _client.auth.signOut();
      }

      final response = await _client.auth.signUp(
        email: _authEmailFor(teacherId),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw StateError(
          'Could not create the teacher account. Please try again.',
        );
      }
      if (response.session == null) {
        throw StateError(
          'Turn off "Confirm email" in Supabase (Authentication > Providers '
          '> Email) so registration can sign in straight away.',
        );
      }

      await _client.from('teachers').insert({
        'id': user.id,
        'teacher_id': teacherId,
        'name': cleanName,
        'subject_area': cleanSubject,
        'school_code': cleanSchoolCode,
      });

      // Registration must not log the teacher in automatically.
      await _client.auth.signOut();
      return teacherId;
    } on AuthException catch (e) {
      await _client.auth.signOut();
      throw StateError(_friendlyAuthError(e.message));
    } on PostgrestException catch (e) {
      await _client.auth.signOut();
      throw StateError('Could not save the teacher profile: ${e.message}');
    }
  }

  Future<TeacherProfile> loginTeacher({
    required String teacherId,
    required String password,
  }) async {
    final displayId = teacherId.trim().toUpperCase();

    try {
      await _client.auth.signInWithPassword(
        email: _authEmailFor(displayId),
        password: password,
      );
    } on AuthException catch (e) {
      throw StateError(_friendlyAuthError(e.message));
    }

    final row = await _client
        .from('teachers')
        .select()
        .eq('teacher_id', displayId)
        .maybeSingle();
    if (row == null) {
      await _client.auth.signOut();
      throw StateError('No teacher profile was found for that Teacher ID.');
    }

    return TeacherProfile(
      teacherId: (row['teacher_id'] as String?) ?? displayId,
      name: (row['name'] as String?) ?? 'Teacher',
      subjectArea: (row['subject_area'] as String?) ?? '',
    );
  }

  Future<List<StudySubject>> searchSubjects({
    required String teacherId,
    required String titleQuery,
  }) async {
    final cleanTeacherId = teacherId.trim().toUpperCase();
    final rows = cleanTeacherId.isEmpty
        ? await _client
              .from('subjects')
              .select()
              .order('updated_at', ascending: false)
              .limit(150)
        : await _client
              .from('subjects')
              .select()
              .eq('teacher_id', cleanTeacherId)
              .order('updated_at', ascending: false)
              .limit(150);

    final query = titleQuery.trim().toLowerCase();
    return rows
        .map(StudySubject.fromRow)
        .where(
          (subject) =>
              query.isEmpty || subject.title.toLowerCase().contains(query),
        )
        .toList();
  }

  Future<List<StudySubject>> teacherSubjects(String teacherId) async {
    final rows = await _client
        .from('subjects')
        .select()
        .eq('teacher_id', teacherId)
        .order('updated_at', ascending: false);
    return rows.map(StudySubject.fromRow).toList();
  }

  Future<StudySubject> saveSubject({
    required TeacherProfile teacher,
    required String title,
    required String description,
    required StudySubject? existing,
    required File? replacementFile,
    required String? replacementFileName,
    required int? replacementFileSize,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('Sign in as a teacher to manage materials.');
    }

    if (replacementFile != null) {
      final extension = (replacementFileName ?? '')
          .split('.')
          .last
          .toLowerCase();
      if (!allowedExtensions.contains(extension)) {
        throw ArgumentError('Choose a PDF, PPT, PPTX, DOC or DOCX file.');
      }
      if ((replacementFileSize ?? 0) > maxFileSizeBytes) {
        throw ArgumentError('Files must be 20 MB or smaller.');
      }
    }

    final now = DateTime.now();
    var filePath = existing?.filePath ?? '';
    var fileUrl = existing?.fileUrl ?? '';
    var fileType = existing?.fileType ?? '';
    var fileSizeBytes = existing?.fileSizeBytes ?? 0;
    String? oldFilePath;

    if (replacementFile != null) {
      final name = (replacementFileName ?? 'material').replaceAll(
        RegExp(r'[^a-zA-Z0-9._-]'),
        '_',
      );
      filePath =
          'subjects/${teacher.teacherId}/${now.millisecondsSinceEpoch}_$name';
      fileType = name.split('.').last.toUpperCase();
      fileSizeBytes = replacementFileSize ?? await replacementFile.length();
      final storage = _client.storage.from(SupabaseConfig.bucket);
      await storage.upload(
        filePath,
        replacementFile,
        fileOptions: FileOptions(contentType: _contentTypeFor(fileType)),
      );
      fileUrl = storage.getPublicUrl(filePath);
      oldFilePath = existing?.filePath;
    }

    if (filePath.isEmpty) {
      throw StateError('Choose a study file before saving the subject.');
    }

    final data = {
      'owner_id': user.id,
      'teacher_id': teacher.teacherId,
      'teacher_name': teacher.name,
      'title': title.trim(),
      'description': description.trim(),
      'file_url': fileUrl,
      'file_path': filePath,
      'file_type': fileType,
      'file_size_bytes': fileSizeBytes,
      'updated_at': now.toIso8601String(),
    };

    final Map<String, dynamic> saved;
    if (existing == null) {
      saved = await _client
          .from('subjects')
          .insert({...data, 'created_at': now.toIso8601String()})
          .select()
          .single();
    } else {
      saved = await _client
          .from('subjects')
          .update(data)
          .eq('id', existing.id)
          .select()
          .single();
    }

    if (oldFilePath != null &&
        oldFilePath.isNotEmpty &&
        oldFilePath != filePath) {
      try {
        await _client.storage.from(SupabaseConfig.bucket).remove([oldFilePath]);
      } catch (_) {
        // The new file is saved; a stale old file should not fail the update.
      }
    }

    return StudySubject.fromRow(saved);
  }

  Future<void> deleteSubject(StudySubject subject) async {
    if (subject.filePath.isNotEmpty) {
      try {
        await _client.storage.from(SupabaseConfig.bucket).remove([
          subject.filePath,
        ]);
      } catch (_) {
        // Remove the database record even if the stored file is already gone.
      }
    }
    await _client.from('subjects').delete().eq('id', subject.id);
  }

  Future<List<int>> downloadSubject(
    StudySubject subject, {
    required ValueChanged<double> onProgress,
  }) async {
    if (subject.fileSizeBytes > maxFileSizeBytes) {
      throw StateError('This file is larger than the 20 MB download limit.');
    }
    onProgress(0.1);
    final bytes = await _client.storage
        .from(SupabaseConfig.bucket)
        .download(subject.filePath);
    onProgress(1);
    return bytes;
  }

  Future<void> logout() => _client.auth.signOut();

  String newLocalId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${_secureRandom(1 << 20)}';

  int _secureRandom(int max) {
    final values = List<int>.generate(4, (_) => 0);
    for (int i = 0; i < values.length; i++) {
      values[i] = DateTime.now().millisecondsSinceEpoch.remainder(256);
    }
    return values.fold(0, (v, b) => (v * 256 + b)) % max;
  }

  static String _contentTypeFor(String fileType) => switch (fileType) {
    'PDF' => 'application/pdf',
    'PPT' => 'application/vnd.ms-powerpoint',
    'PPTX' => 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'DOC' => 'application/msword',
    'DOCX' =>
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    _ => 'application/octet-stream',
  };
}
