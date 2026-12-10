import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:trippocket/services/auth_service.dart';

/// State management for Firebase authentication.
class AuthProvider extends ChangeNotifier {
  // ignore: prefer_initializing_formals
  AuthProvider({required AuthService authService})
    : _authService = authService {
    _user = _authService.currentUser;
    _subscription = _authService.authStateChanges.listen((user) {
      _user = user;
      _isInitializing = false;
      notifyListeners();
    });
  }

  final AuthService _authService;
  StreamSubscription<AuthUser?>? _subscription;

  AuthUser? _user;
  bool _isInitializing = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  AuthUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> signIn({required String email, required String password}) {
    return _runAuthAction(
      () => _authService.signIn(email: email, password: password),
    );
  }

  Future<bool> register({required String email, required String password}) {
    return _runAuthAction(
      () => _authService.register(email: email, password: password),
    );
  }

  Future<bool> sendPasswordResetEmail({required String email}) {
    return _runAuthAction(
      () => _authService.sendPasswordResetEmail(email: email),
    );
  }

  Future<void> signOut() async {
    _errorMessage = null;
    await _authService.signOut();
  }

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    if (_isSubmitting) return false;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on AuthFailure catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
