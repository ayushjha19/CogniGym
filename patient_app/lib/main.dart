import 'package:flutter/material.dart';
import 'app/app.dart';
import 'services/tts_service.dart';
import 'services/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pre-initialize background audio & sync routines
  await TTSService().init();
  SyncService().initialize();

  runApp(const CogniGymApp());
}
