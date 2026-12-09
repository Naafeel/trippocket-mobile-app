import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/app/auth_gate.dart';
import 'package:trippocket/core/theme/app_theme.dart';
import 'package:trippocket/providers/auth_provider.dart';
import 'package:trippocket/services/auth_service.dart';

/// Root application widget for TripPocket.
class TripPocketApp extends StatelessWidget {
  const TripPocketApp({super.key, this.authService});

  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthProvider>(
      create: (_) =>
          AuthProvider(authService: authService ?? FirebaseAuthService()),
      child: MaterialApp(
        title: 'TripPocket',
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}
