import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../data/study_cloud_service.dart';
import '../models/study_note.dart';
import '../models/study_subject.dart';
import '../models/study_task.dart';
import '../models/teacher_profile.dart';

class StudyController extends ChangeNotifier {
  StudyController({
    required LocalStore localStore,
    required StudyCloudService? cloudService,
    required String? initialCloudMessage,
  }) : _localStore = localStore,
       _cloudService = cloudService,
       cloudMessage = initialCloudMessage {
    unawaited(_watchConnectivity());
  }

  final LocalStore _localStore;
  final StudyCloudService? _cloudService;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  List<StudyNote> notes = [];
  List<StudyTask> tasks = [];
  List<DownloadedSubject> downloads = [];
  List<StudySubject> searchResults = [];
  List<StudySubject> recentSearches = [];
  TeacherProfile? currentTeacher;
  bool studentMode = false;
  bool isOnline = true;
  bool isSearching = false;
  double? downloadProgress;
  String? searchError;
  String? cloudMessage;

  bool get cloudConfigured => _cloudService != null;
  bool get canUseCloud => cloudConfigured && isOnline;

  Future<void> loadLocalData() async {
    notes = _localStore.readNotes();
    tasks = _localStore.readTasks();
    downloads = _localStore.readDownloads();
    notifyListeners();
  }

  Future<void> _watchConnectivity() async {
    try {
      final connectivity = Connectivity();
      final initial = await connectivity.checkConnectivity();
      _setConnectivity(initial);
      _connectivitySubscription = connectivity.onConnectivityChanged.listen(
        _setConnectivity,
      );
    } catch (_) {
      isOnline = true;
    }
  }

  void _setConnectivity(List<ConnectivityResult> results) {
    final connected = results.any(
      (result) => result != ConnectivityResult.none,
    );
    if (isOnline == connected) return;
    isOnline = connected;
    if (!connected) {
      cloudMessage =
          'You are offline. Saved files, notes and tasks are still available.';
    } else if (cloudConfigured) {
      cloudMessage = null;
    }
    notifyListeners();
  }

  Future<bool> enterAsStudent() async {
    studentMode = true;
    var authenticated = false;
    if (canUseCloud) {
      try {
        await _cloudService!.enterAsStudent();
        cloudMessage = null;
        authenticated = true;
      } catch (_) {
        cloudMessage = 'Student browsing is unavailable right now. Your offline tools still work.';
      }
    }
    notifyListeners();
    return authenticated;
  }

  Future<void> searchSubjects({
    required String teacherId,
    required String titleQuery,
  }) async {
    searchError = null;
    if (!canUseCloud) {
      searchResults = [];
      searchError = isOnline ? 'Online search is not available right now.' : 'Search needs an internet connection. Try again when you are online.';
      notifyListeners();
      return;
    }

    isSearching = true;
    notifyListeners();
    try {
      searchResults = await _cloudService!.searchSubjects(
        teacherId: teacherId,
        titleQuery: titleQuery,
      );
      searchError = null;
      cloudMessage = null;
      _addRecentSearch(teacherId, titleQuery);
    } catch (_) {
      searchError =
          'We could not load subjects. Check your connection and try again.';
      cloudMessage = searchError;
    } finally {
      isSearching = false;
      notifyListeners();
    }
  }

  Future<void> downloadSubject(StudySubject subject) async {
    if (!canUseCloud) {
      throw StateError(
        'Downloading study materials needs an internet connection.',
      );
    }
    if (downloads.any((item) => item.subject.id == subject.id)) return;

    downloadProgress = 0;
    notifyListeners();
    try {
      final bytes = await _cloudService!.downloadSubject(
        subject,
        onProgress: (progress) {
          downloadProgress = progress.clamp(0, 1);
          notifyListeners();
        },
      );
      final filePath = await _localStore.writeDownloadedFile(
        subjectId: subject.id,
        extension: subject.fileType,
        bytes: bytes,
      );
      final download = DownloadedSubject(
        subject: subject,
        localFilePath: filePath,
        downloadedAt: DateTime.now(),
      );
      await _localStore.saveDownload(download);
      downloads = _localStore.readDownloads();
      cloudMessage = null;
    } catch (_) {
      cloudMessage =
          'Download failed. Check your connection and retry the file.';
      rethrow;
    } finally {
      downloadProgress = null;
      notifyListeners();
    }
  }

  Future<void> removeDownload(DownloadedSubject download) async {
    await _localStore.removeDownload(download);
    downloads = _localStore.readDownloads();
    notifyListeners();
  }

  Future<void> saveNote({
    required String? id,
    required String title,
    required String body,
    required String? subjectId,
  }) async {
    if (title.trim().isEmpty) {
      throw ArgumentError('Note title is required.');
    }
    final note = StudyNote(
      id: id ?? _newId(),
      title: title.trim(),
      body: body.trim(),
      subjectId: subjectId,
      updatedAt: DateTime.now(),
    );
    await _localStore.saveNote(note);
    notes = _localStore.readNotes();
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    await _localStore.deleteNote(id);
    notes = _localStore.readNotes();
    notifyListeners();
  }

  Future<void> saveTask({
    required String? id,
    required String title,
    required DateTime? dueDate,
    bool isDone = false,
  }) async {
    if (title.trim().isEmpty) {
      throw ArgumentError('Task title is required.');
    }
    final matches = id == null
        ? <StudyTask>[]
        : tasks.where((task) => task.id == id).toList();
    final previous = matches.isEmpty ? null : matches.first;
    final task = StudyTask(
      id: id ?? _newId(),
      title: title.trim(),
      dueDate: dueDate,
      isDone: previous?.isDone ?? isDone,
    );
    await _localStore.saveTask(task);
    tasks = _localStore.readTasks();
    notifyListeners();
  }

  Future<void> toggleTask(StudyTask task) async {
    await _localStore.saveTask(task.copyWith(isDone: !task.isDone));
    tasks = _localStore.readTasks();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await _localStore.deleteTask(id);
    tasks = _localStore.readTasks();
    notifyListeners();
  }

  Future<String> registerTeacher({
    required String name,
    required String subjectArea,
    required String password,
    required String schoolCode,
  }) async {
    if (name.trim().isEmpty) {
      throw ArgumentError('Name is required.');
    }
    if (subjectArea.trim().isEmpty) {
      throw ArgumentError('Subject area is required.');
    }
    if (password.trim().length < 6) {
      throw ArgumentError('Password must be at least 6 characters.');
    }
    if (schoolCode.trim().isEmpty) {
      throw ArgumentError('School code is required.');
    }
    if (!canUseCloud) {
      throw StateError('Teacher registration needs an internet connection.');
    }
    return _cloudService!.registerTeacher(
      name: name,
      subjectArea: subjectArea,
      password: password,
      schoolCode: schoolCode,
    );
  }

  Future<void> loginTeacher({
    required String teacherId,
    required String password,
  }) async {
    if (teacherId.trim().isEmpty) {
      throw ArgumentError('Teacher ID is required.');
    }
    if (password.trim().isEmpty) {
      throw ArgumentError('Password is required.');
    }
    if (!canUseCloud) {
      throw StateError('Teacher sign-in needs an internet connection.');
    }
    currentTeacher = await _cloudService!.loginTeacher(
      teacherId: teacherId,
      password: password,
    );
    studentMode = false;
    cloudMessage = null;
    notifyListeners();
  }

  Future<List<StudySubject>> teacherSubjects(String teacherId) async {
    if (!canUseCloud) {
      throw StateError('Teacher materials need an internet connection.');
    }
    return _cloudService!.teacherSubjects(teacherId);
  }

  Future<void> saveTeacherSubject({
    required String title,
    required String description,
    required StudySubject? existing,
    required File? replacementFile,
    required String? replacementFileName,
    required int? replacementFileSize,
  }) async {
    if (title.trim().isEmpty) {
      throw ArgumentError('Subject title is required.');
    }
    final teacher = currentTeacher;
    if (teacher == null || !canUseCloud) {
      throw StateError('Sign in online to manage teacher materials.');
    }
    await _cloudService!.saveSubject(
      teacher: teacher,
      title: title,
      description: description,
      existing: existing,
      replacementFile: replacementFile,
      replacementFileName: replacementFileName,
      replacementFileSize: replacementFileSize,
    );
  }

  Future<void> deleteTeacherSubject(StudySubject subject) async {
    final teacher = currentTeacher;
    if (teacher == null || !canUseCloud) {
      throw StateError('Sign in online to manage teacher materials.');
    }
    if (subject.teacherId != teacher.teacherId) {
      throw StateError('You can only remove your own subjects.');
    }
    await _cloudService!.deleteSubject(subject);
  }

  Future<void> logoutTeacher() async {
    await _cloudService?.logout();
    currentTeacher = null;
    studentMode = false;
    notifyListeners();
  }

  /// Leaves student browsing and returns to the welcome screen.
  void exitStudentMode() {
    studentMode = false;
    notifyListeners();
  }

  String _newId() =>
      _cloudService?.newLocalId() ??
      '${DateTime.now().microsecondsSinceEpoch}_${notes.length + tasks.length}';

  void _addRecentSearch(String teacherId, String titleQuery) {
    final entry = StudySubject(
      id: 'recent-${DateTime.now().millisecondsSinceEpoch}',
      teacherId: teacherId.trim(),
      teacherName: '',
      title: titleQuery.trim(),
      description: '',
      fileUrl: '',
      filePath: '',
      fileType: '',
      fileSizeBytes: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    recentSearches.removeWhere((r) => r.title == entry.title);
    recentSearches.insert(0, entry);
    if (recentSearches.length > 10) recentSearches.removeLast();
  }

  @override
  void dispose() {
    unawaited(_connectivitySubscription?.cancel());
    super.dispose();
  }
}
