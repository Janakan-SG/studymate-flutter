import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/supabase_config.dart';
import 'data/local_store.dart';
import 'data/study_cloud_service.dart';
import 'state/study_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final localStore = await LocalStore.open();
  StudyCloudService? cloudService;
  String? cloudMessage;

  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
      );
      cloudService = StudyCloudService();
      debugPrint('StudyMate: Supabase ready (${SupabaseConfig.url}).');
    } catch (e) {
      debugPrint('StudyMate: Supabase init failed -> $e');
      cloudMessage = 'Cloud is unavailable right now. Offline mode active.';
    }
  } else {
    cloudMessage = 'Cloud is not configured. Offline mode active.';
    debugPrint(
      'StudyMate: Supabase not configured. Fill lib/core/supabase_config.dart.',
    );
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
