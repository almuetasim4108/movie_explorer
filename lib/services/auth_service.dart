import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_oauth_config.dart';

class AuthFailure implements Exception {
  const AuthFailure(this.translationKey, [this.message]);

  final String translationKey;
  final String? message;

  @override
  String toString() => message ?? 'AuthFailure($translationKey)';
}

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth;

  final FirebaseAuth? _firebaseAuth;
  static Future<void>? _googleInitialization;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;
  GoogleSignIn get _googleSignIn => GoogleSignIn.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signUp(String email, String password) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> signInWithGoogle() async {
    await _initializeGoogleSignIn();

    if (!_googleSignIn.supportsAuthenticate()) {
      throw const AuthFailure('error.googleUnsupported');
    }

    final googleUser = await _googleSignIn.authenticate();
    final idToken = googleUser.authentication.idToken;

    if (idToken == null) {
      throw const AuthFailure('error.missingGoogleToken');
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _auth.signOut();

    try {
      await _initializeGoogleSignIn();
      await _googleSignIn.signOut();
    } catch (error, stackTrace) {
      // Firebase is the source of truth for app authentication state.
      debugPrint(error.toString());

      if (error is FirebaseAuthException) {
        // ignore: avoid_print
        print(error.code);
        // ignore: avoid_print
        print(error.message);
      }

      debugPrintStack(stackTrace: stackTrace);
    }
  }

  String errorKeyFor(Object error) {
    if (error is AuthFailure) {
      return error.translationKey;
    }

    if (error is GoogleSignInException) {
      return switch (error.code) {
        GoogleSignInExceptionCode.canceled => 'error.googleCancelled',
        GoogleSignInExceptionCode.interrupted => 'error.googleCancelled',
        GoogleSignInExceptionCode.uiUnavailable => 'error.googleUnsupported',
        _ => 'error.googleFailed',
      };
    }

    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'wrong-password' => 'error.wrongPassword',
        'invalid-email' => 'error.invalidEmail',
        'user-not-found' => 'error.userNotFound',
        'email-already-in-use' => 'error.emailAlreadyInUse',
        'weak-password' => 'error.weakPassword',
        'invalid-credential' => 'error.invalidCredential',
        'operation-not-allowed' => 'error.operationNotAllowed',
        'network-request-failed' => 'error.network',
        _ => 'error.authFailed',
      };
    }

    return 'error.authFailed';
  }

  Future<void> _initializeGoogleSignIn() {
    final existingInitialization = _googleInitialization;

    if (existingInitialization != null) {
      return existingInitialization;
    }

    final initialization = _initializeGoogleSignInInternal();
    _googleInitialization = initialization;

    return initialization.catchError((Object error, StackTrace stackTrace) {
      _googleInitialization = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  Future<void> _initializeGoogleSignInInternal() async {
    String? serverClientId;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      serverClientId = await FirebaseOAuthConfig.androidWebClientId();

      if (serverClientId == null || serverClientId.isEmpty) {
        throw const AuthFailure(
          'error.googleServerClientIdMissing',
          'Google Sign-In serverClientId is missing on Android. The Firebase Android config did not generate default_web_client_id. Enable Google Sign-In in Firebase Authentication, add SHA-1/SHA-256 for com.example.movie_explorer, then download and replace android/app/google-services.json.',
        );
      }
    }

    await _googleSignIn.initialize(serverClientId: serverClientId);
  }
}
