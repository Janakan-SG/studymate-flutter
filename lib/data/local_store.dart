import 'dart:convert';
import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/study_note.dart';
import '../models/study_subject.dart';
import '../models/study_task.dart';

class LocalStore {
  LocalStore._({
    required Box<String> notesBox,
    required Box<String> tasksBox,
    required Box<String> downloadsBox,
  }) : _notesBox = notesBox,
        _tasksBox = tasksBox,
        _downloadsBox = downloadsBox;

  final Box<String> _notesBox;
  final Box<String> _tasksBox;
  final Box<String> _downloadsBox;

  static Future<LocalStore> open() async {
    return LocalStore._(
      notesBox: await Hive.openBox<String>('study_notes'),
      tasksBox: await Hive.openBox<String>('study_tasks'),
      downloadsBox: await Hive.openBox<String>('downloaded_subjects'),
    );
  }

  List<StudyNote> readNotes() =>
      _notesBox.values
          .map((value) => StudyNote.fromMap(_decode(value)))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  List<StudyTask> readTasks() =>
      _tasksBox.values
          .map((value) => StudyTask.fromMap(_decode(value)))
          .toList()
        ..sort((a, b) {
          if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
          return (a.dueDate ?? DateTime(9999)).compareTo(
            b.dueDate ?? DateTime(9999),
          );
        });

  List<DownloadedSubject> readDownloads() =>
      _downloadsBox.values
          .map((value) => DownloadedSubject.fromMap(_decode(value)))
          .toList()
        ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));

  Future<void> saveNote(StudyNote note) =>
      _notesBox.put(note.id, jsonEncode(note.toMap()));

  Future<void> deleteNote(String id) => _notesBox.delete(id);

  Future<void> saveTask(StudyTask task) =>
      _tasksBox.put(task.id, jsonEncode(task.toMap()));

  Future<void> deleteTask(String id) => _tasksBox.delete(id);

  Future<String> writeDownloadedFile({
    required String subjectId,
    required String extension,
    required List<int> bytes,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final downloadsDirectory = Directory(
      '${directory.path}${Platform.pathSeparator}studymate_files',
    );
    await downloadsDirectory.create(recursive: true);

    final safeId = subjectId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final safeExtension = extension.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    final filePath =
        '${downloadsDirectory.path}${Platform.pathSeparator}$safeId.$safeExtension';
    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<void> saveDownload(DownloadedSubject download) =>
      _downloadsBox.put(download.subject.id, jsonEncode(download.toMap()));

  Future<void> removeDownload(DownloadedSubject download) async {
    final file = File(download.localFilePath);
    if (await file.exists()) await file.delete();
    await _downloadsBox.delete(download.subject.id);
  }

  static Map<String, dynamic> _decode(String value) =>
      Map<String, dynamic>.from(jsonDecode(value) as Map);
}