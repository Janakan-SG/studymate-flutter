import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../models/study_subject.dart';

class StudyCloudService {
  StudyCloudService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseFunctions? functions,
  }) : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  static const maxFileSizeBytes = 20 * 1024 * 1024;
  static const allowedExtensions = {'pdf', 'ppt', 'pptx', 'doc', 'docx'};

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseFunctions _functions;

  User? get currentUser => _auth.currentUser;

  // Student: sign in anonymously
  Future<void> enterAsStudent() async {
    if (_auth.currentUser?.isAnonymous == true) return;
    if (_auth.currentUser != null) await _auth.signOut();
    await _auth.signInAnonymously();
  }

  // Teacher: register via callable function
  Future<String> registerTeacher({
    required String name,
    required String subjectArea,
    required String password,
    required String schoolCode,
  }) async {
    final callable = _functions.httpsCallable('registerTeacher');
    final response = await callable.call<Map<String, dynamic>>({
      'name': name.trim(),
      'subjectArea': subjectArea.trim(),
      'password': password,
      'schoolCode': schoolCode.trim(),
    });
    final teacherId = response.data['teacherId'];
    if (teacherId is! String || teacherId.isEmpty) {
      throw StateError('The registration service did not return a Teacher ID.');
    }
    return teacherId;
  }

  // Teacher: sign in with Teacher ID + password
  Future<TeacherProfile> loginTeacher({
    required String teacherId,
    required String password,
  }) async {
    final displayId = teacherId.trim().toUpperCase();
    final authId = displayId.replaceAll(RegExp(r'[^A-Z0-9]'), '');
    await _auth.signInWithEmailAndPassword(
      email: '$authId@yourapp.com',
      password: password,
    );
    final snapshot = await _firestore.collection('teachers').doc(displayId).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      await _auth.signOut();
      throw StateError('No teacher profile was found for that Teacher ID.');
    }
    return TeacherProfile(
      teacherId: displayId,
      name: (data['name'] as String?) ?? 'Teacher',
      subjectArea: (data['subjectArea'] as String?) ?? '',
    );
  }

  // Search subjects (with optional teacher filter)
  Future<List<StudySubject>> searchSubjects({
    required String teacherId,
    required String titleQuery,
  }) async {
    Query<Map<String, dynamic>> query =
    _firestore.collection('subjects').limit(150);
    if (teacherId.trim().isNotEmpty) {
      query = _firestore
          .collection('subjects')
          .where('teacherId', isEqualTo: teacherId.trim().toUpperCase())
          .limit(150);
    }

    final snapshot = await query.get();
    final subjects =
    snapshot.docs
        .map((doc) => StudySubject.fromFirestore(doc.id, doc.data()))
        .where(
          (subject) =>
      titleQuery.trim().isEmpty ||
          subject.title.toLowerCase().contains(
            titleQuery.trim().toLowerCase(),
          ),
    )
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return subjects;
  }

  // Get teacher's own subjects
  Future<List<StudySubject>> teacherSubjects(String teacherId) async {
    final snapshot = await _firestore
        .collection('subjects')
        .where('teacherId', isEqualTo: teacherId)
        .get();
    return snapshot.docs
        .map((doc) => StudySubject.fromFirestore(doc.id, doc.data()))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  // Save/create a subject (teacher)
  Future<StudySubject> saveSubject({
    required TeacherProfile teacher,
    required String title,
    required String description,
    required StudySubject? existing,
    required File? replacementFile,
    required String? replacementFileName,
    required int? replacementFileSize,
  }) async {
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
    final document = existing == null
        ? _firestore.collection('subjects').doc()
        : _firestore.collection('subjects').doc(existing.id);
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
      filePath = 'subjects/${teacher.teacherId}/${document.id}/$name';
      fileType = name.split('.').last.toUpperCase();
      fileSizeBytes = replacementFileSize ?? await replacementFile.length();
      final reference = _storage.ref().child(filePath);
      await reference.putFile(
        replacementFile,
        SettableMetadata(contentType: _contentTypeFor(fileType)),
      );
      fileUrl = await reference.getDownloadURL();
      oldFilePath = existing?.filePath;
    }

    if (filePath.isEmpty) {
      throw StateError('Choose a study file before saving the subject.');
    }

    final createdAt = existing?.createdAt ?? now;
    await document.set({
      'teacherId': teacher.teacherId,
      'teacherName': teacher.name,
      'title': title.trim(),
      'description': description.trim(),
      'fileUrl': fileUrl,
      'filePath': filePath,
      'fileType': fileType,
      'fileSizeBytes': fileSizeBytes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(now),
    });

    if (oldFilePath != null &&
        oldFilePath.isNotEmpty &&
        oldFilePath != filePath) {
      await _storage.ref().child(oldFilePath).delete();
    }

    return StudySubject(
      id: document.id,
      teacherId: teacher.teacherId,
      teacherName: teacher.name,
      title: title.trim(),
      description: description.trim(),
      fileUrl: fileUrl,
      filePath: filePath,
      fileType: fileType,
      fileSizeBytes: fileSizeBytes,
      createdAt: createdAt,
      updatedAt: now,
    );
  }

  // Delete a subject (teacher)
  Future<void> deleteSubject(StudySubject subject) async {
    if (subject.filePath.isNotEmpty) {
      await _storage.ref().child(subject.filePath).delete();
    }
    await _firestore.collection('subjects').doc(subject.id).delete();
  }

  // Download a subject file (student)
  Future<List<int>> downloadSubject(
      StudySubject subject, {
        required ValueChanged<double> onProgress,
      }) async {
    if (subject.fileSizeBytes > maxFileSizeBytes) {
      throw StateError('This file is larger than the 20 MB download limit.');
    }
    final directory = await Directory.systemTemp.createTemp('studymate_');
    final tempFile = File(
      '${directory.path}${Platform.pathSeparator}${subject.id}.${subject.fileType.toLowerCase()}',
    );
    final task = _storage.ref().child(subject.filePath).writeToFile(tempFile);
    final subscription = task.snapshotEvents.listen((snapshot) {
      if (snapshot.totalBytes > 0) {
        onProgress(snapshot.bytesTransferred / snapshot.totalBytes);
      }
    });
    try {
      await task;
      onProgress(1);
      return await tempFile.readAsBytes();
    } finally {
      await subscription.cancel();
      if (await tempFile.exists()) await tempFile.delete();
      if (await directory.exists()) await directory.delete();
    }
  }

  Future<void> logout() => _auth.signOut();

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
    'PPTX' =>
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'DOC' => 'application/msword',
    'DOCX' =>
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    _ => 'application/octet-stream',
  };
}