import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:trippocket/providers/auth_provider.dart';
import 'package:trippocket/services/auth_service.dart';

class FakeAuthService implements AuthService {
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _currentUser;
  bool shouldFail = false;

  @override
  Stream<AuthUser?> get authStateChanges => _controller.stream;

  @override
  AuthUser? get currentUser => _currentUser;

  void emitUser(AuthUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (shouldFail) throw const AuthFailure('Invalid email or password.');
    emitUser(AuthUser(uid: 'uid-1', email: email));
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    if (shouldFail) throw const AuthFailure('Email already in use.');
    emitUser(AuthUser(uid: 'uid-2', email: email));
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    if (shouldFail) throw const AuthFailure('Unable to send reset email.');
  }

  @override
  Future<void> signOut() async {
    emitUser(null);
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  group('AuthProvider', () {
    late FakeAuthService fakeAuthService;
    late AuthProvider authProvider;

    setUp(() {
      fakeAuthService = FakeAuthService();
      authProvider = AuthProvider(authService: fakeAuthService);
    });

    tearDown(() {
      authProvider.dispose();
      fakeAuthService.dispose();
    });

    test('signIn updates authenticated user on success', () async {
      final result = await authProvider.signIn(
        email: 'traveler@example.com',
        password: 'password123',
      );
      await Future<void>.delayed(Duration.zero);

      expect(result, isTrue);
      expect(authProvider.isAuthenticated, isTrue);
      expect(authProvider.user?.email, 'traveler@example.com');
      expect(authProvider.errorMessage, isNull);
    });

    test('signIn surfaces AuthFailure message on error', () async {
      fakeAuthService.shouldFail = true;

      final result = await authProvider.signIn(
        email: 'traveler@example.com',
        password: 'wrong',
      );

      expect(result, isFalse);
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.errorMessage, 'Invalid email or password.');
    });

    test('signOut clears authenticated user', () async {
      await authProvider.signIn(
        email: 'traveler@example.com',
        password: 'password123',
      );
      await Future<void>.delayed(Duration.zero);
      expect(authProvider.isAuthenticated, isTrue);

      await authProvider.signOut();
      await Future<void>.delayed(Duration.zero);
      expect(authProvider.isAuthenticated, isFalse);
      expect(authProvider.user, isNull);
    });
  });
}
