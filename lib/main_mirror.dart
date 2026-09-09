import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'mirror/mirror_app.dart';

/// Run this file directly (flutter run -t lib/main_mirror.dart) to preview
/// the new "Mirror" redesign in isolation, without touching the app's
/// existing main().
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MirrorApp());
}
