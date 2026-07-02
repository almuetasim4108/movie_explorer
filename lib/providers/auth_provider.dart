import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService, bool listenToAuthChanges = true})
    : _authService = authService ?? AuthService() {
    if (listenToAuthChanges) {
      _user = _authService.currentUser;
      _authStateSubscription = _authService.authStateChanges.listen(
        (user) {
          _user = user;
          _errorKey = null;
          notifyListeners();
        },
        onError: (Object error) {
          _user = null;
          _errorKey = _authService.errorKeyFor(error);
          notifyListeners();
        },
      );
    }
  }

  final AuthService _authService;
  StreamSubscription<User?>? _authStateSubscription;

  User? _user;
  bool _isLoading = false;
  String? _errorKey;
  String? _googleSignInErrorMessage;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorKey => _errorKey;
  String? get googleSignInErrorMessage => _googleSignInErrorMessage;

  Future<void> checkAuthStatus() async {
    _setLoading(true);

    try {
      _user =
          _authService.currentUser ?? await _authService.authStateChanges.first;
      _errorKey = null;
    } catch (error) {
      _user = null;
      _errorKey = _authService.errorKeyFor(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);

    try {
      final credential = await _authService.signIn(email, password);
      _user = credential.user;
      _errorKey = null;
      return true;
    } catch (error) {
      _errorKey = _authService.errorKeyFor(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signup({required String email, required String password}) async {
    _setLoading(true);

    try {
      final credential = await _authService.signUp(email, password);
      _user = credential.user;
      _errorKey = null;
      return true;
    } catch (error) {
      _errorKey = _authService.errorKeyFor(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> loginWithGoogle() async {
    _setLoading(true);

    try {
      final credential = await _authService.signInWithGoogle();
      _user = credential.user;
      _errorKey = null;
      _googleSignInErrorMessage = null;
      return true;
    } catch (error, stackTrace) {
      _logGoogleSignInError(error, stackTrace);
      _errorKey = _authService.errorKeyFor(error);
      _googleSignInErrorMessage = _actualGoogleSignInErrorMessage(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);

    try {
      await _authService.signOut();
      _user = null;
      _errorKey = null;
    } catch (error) {
      _errorKey = _authService.errorKeyFor(error);
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _errorKey = null;
    _googleSignInErrorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }

  void _logGoogleSignInError(Object error, StackTrace stackTrace) {
    debugPrint(error.toString());

    if (error is FirebaseAuthException) {
      // ignore: avoid_print
      print(error.code);
      // ignore: avoid_print
      print(error.message);
    }

    debugPrintStack(stackTrace: stackTrace);
  }

  String _actualGoogleSignInErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      final message = error.message;

      if (message == null || message.isEmpty) {
        return error.code;
      }

      return '${error.code}: $message';
    }

    return error.toString();
  }
}
