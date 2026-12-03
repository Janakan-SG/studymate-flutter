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
  // 1. Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Hive (local database for offline notes/tasks)
  await Hive.initFlutter();

  // 3. Open the local store
  final localStore = await LocalStore.open();

  // 4. Try to initialize Firebase (online features)
  StudyCloudService? cloudService;
  String? cloudMessage;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    cloudService = StudyCloudService();
  } catch (_) {
    // Firebase not configured — app will work offline
    cloudMessage = 'Firebase not configured. Offline mode active.';
  }

  // 5. Run the app with state management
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