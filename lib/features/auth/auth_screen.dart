import 'package:flutter/material.dart';

import 'package:trippocket/features/auth/login_screen.dart';
import 'package:trippocket/features/auth/register_screen.dart';

/// Switches between [LoginScreen] and [RegisterScreen].
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _showLogin = true;

  @override
  Widget build(BuildContext context) {
    if (_showLogin) {
      return LoginScreen(
        onSwitchToRegister: () {
          setState(() {
            _showLogin = false;
          });
        },
      );
    }

    return RegisterScreen(
      onSwitchToLogin: () {
        setState(() {
          _showLogin = true;
        });
      },
    );
  }
}
