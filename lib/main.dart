import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    // Until `flutterfire configure` has been run, the app works offline.
    debugPrint('Firebase not configured yet, running offline: $error');
  }
  runApp(const ProviderScope(child: FullFitnessApp()));
}
