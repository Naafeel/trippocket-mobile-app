import 'package:flutter/material.dart';

import 'package:trippocket/app/main_shell.dart';
import 'package:trippocket/core/theme/app_theme.dart';

/// Root application widget for TripPocket.
class TripPocketApp extends StatelessWidget {
  const TripPocketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TripPocket',
      theme: AppTheme.lightTheme,
      home: const MainShell(),
    );
  }
}
