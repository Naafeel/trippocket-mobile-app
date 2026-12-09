import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/core/theme/app_theme.dart';
import 'package:trippocket/features/auth/auth_screen.dart';
import 'package:trippocket/providers/auth_provider.dart';

import 'auth_provider_test.dart';

void main() {
  Widget buildTestApp(AuthProvider authProvider) {
    return ChangeNotifierProvider<AuthProvider>.value(
      value: authProvider,
      child: MaterialApp(theme: AppTheme.lightTheme, home: const AuthScreen()),
    );
  }

  testWidgets('LoginScreen validates empty email and password', (
    WidgetTester tester,
  ) async {
    final fakeService = FakeAuthService();
    final authProvider = AuthProvider(authService: fakeService);
    addTearDown(() {
      authProvider.dispose();
      fakeService.dispose();
    });

    await tester.pumpWidget(buildTestApp(authProvider));

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pump();

    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
  });

  testWidgets('RegisterScreen validates mismatched passwords', (
    WidgetTester tester,
  ) async {
    final fakeService = FakeAuthService();
    final authProvider = AuthProvider(authService: fakeService);
    addTearDown(() {
      authProvider.dispose();
      fakeService.dispose();
    });

    await tester.pumpWidget(buildTestApp(authProvider));

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'user@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'password123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'different123',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
    await tester.pump();

    expect(find.text('Passwords do not match.'), findsOneWidget);
  });
}
