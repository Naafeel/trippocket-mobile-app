import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:trippocket/app/app.dart';
import 'package:trippocket/app/startup_error_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    runApp(const TripPocketApp());
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
    runApp(const StartupErrorApp());
  }
}
