import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/app/main_shell.dart';
import 'package:trippocket/core/widgets/loading_indicator.dart';
import 'package:trippocket/features/auth/auth_screen.dart';
import 'package:trippocket/providers/auth_provider.dart';

/// Routes between loading, authentication, and the main application shell.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(
        body: LoadingIndicator(label: 'Checking session...'),
      );
    }

    if (!auth.isAuthenticated) {
      return const AuthScreen();
    }

    // Keyed by UID so user-specific shell state is disposed on sign-out.
    return MainShell(key: ValueKey(auth.user!.uid));
  }
}
