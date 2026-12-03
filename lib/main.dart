import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/local_store.dart';
import 'data/study_cloud_service.dart';
import 'firebase_options.dart';
import 'state/study_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final localStore = await LocalStore.open();
  StudyCloudService? cloudService;
  String? cloudMessage;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    cloudService = StudyCloudService();
  } catch (_) {
    cloudMessage = 'Firebase not configured. Offline mode active.';
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => StudyController(
        localStore: localStore,
        cloudService: cloudService,
        initialCloudMessage: cloudMessage,
      )..loadLocalData(),
      child: const StudyMateApp(),
    ),
  );
}