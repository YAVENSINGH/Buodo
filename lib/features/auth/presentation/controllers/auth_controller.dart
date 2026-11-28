import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive_ce/hive.dart';
import '../../../../core/services/hive_init.dart';

class AuthState {
  const AuthState({
    this.isAuthenticated = false,
    this.isGuest = false,
    this.userName = 'KRISHNA',
    this.userEmail = '',
  });

  final bool isAuthenticated;
  final bool isGuest;
  final String userName;
  final String userEmail;

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isGuest,
    String? userName,
    String? userEmail,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isGuest: isGuest ?? this.isGuest,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  static const _keyIsGuest = 'is_guest';
  static bool _googleInitialized = false;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  Box get _box => Hive.box(HiveInitService.authBoxName);

  @override
  AuthState build() {
    final sub = _auth.authStateChanges().listen((user) {
      if (user != null) {
        state = _stateFromUser(user);
      } else if (!(_box.get(_keyIsGuest, defaultValue: false) as bool)) {
        state = const AuthState(isAuthenticated: false);
      }
    });
    ref.onDispose(sub.cancel);

    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      return _stateFromUser(currentUser);
    }

    final localGuest = _box.get(_keyIsGuest, defaultValue: false) as bool;
    if (localGuest) {
      return const AuthState(
        isAuthenticated: true,
        isGuest: true,
        userName: 'GUEST',
        userEmail: 'Anonymous session',
      );
    }

    return const AuthState(isAuthenticated: false);
  }

  AuthState _stateFromUser(User user) {
    final isAnon = user.isAnonymous;
    final rawName = user.displayName?.trim();
    final fallbackName = user.email?.split('@').first ?? 'Member';
    return AuthState(
      isAuthenticated: true,
      isGuest: isAnon,
      userName: isAnon
          ? 'GUEST'
          : (rawName != null && rawName.isNotEmpty ? rawName : fallbackName),
      userEmail: isAnon ? 'Anonymous session' : (user.email ?? ''),
    );
  }

  /// Returns null on success, or an error message string on failure.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Enter a valid email address';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    try {
      await _box.put(_keyIsGuest, false);
      final cred = await _auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      if (cred.user != null) {
        state = _stateFromUser(cred.user!);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } catch (_) {
      return 'Could not sign in. Please try again.';
    }
  }

  /// Returns null on success, or an error message string on failure.
  Future<String?> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();

    if (cleanName.length < 2) {
      return 'Enter your name';
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Enter a valid email address';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    try {
      await _box.put(_keyIsGuest, false);
      final cred = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      await cred.user?.updateDisplayName(cleanName);
      await cred.user?.reload();
      final updatedUser = _auth.currentUser ?? cred.user;
      if (updatedUser != null) {
        state = _stateFromUser(updatedUser);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } catch (_) {
      return 'Could not create account. Please try again.';
    }
  }

  /// Returns null on success, 'cancelled' if user backed out, or error message.
  Future<String?> signInWithGoogle() async {
    try {
      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize();
        _googleInitialized = true;
      }

      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        return 'Google sign-in did not return an ID token';
      }

      await _box.put(_keyIsGuest, false);
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred = await _auth.signInWithCredential(credential);
      if (userCred.user != null) {
        state = _stateFromUser(userCred.user!);
      }
      return null;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return 'cancelled';
      }
      return e.description ?? 'Google sign-in failed (${e.code.name})';
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } catch (e) {
      return 'Google sign-in failed: $e';
    }
  }

  Future<void> continueAsGuest() async {
    try {
      await _auth.signInAnonymously();
    } catch (_) {
      // Fallback to local anonymous session if Anonymous Auth isn't toggled in Console
      await _box.put(_keyIsGuest, true);
      state = const AuthState(
        isAuthenticated: true,
        isGuest: true,
        userName: 'GUEST',
        userEmail: 'Anonymous session',
      );
    }
  }

  Future<void> logout() async {
    await _box.put(_keyIsGuest, false);
    try {
      await _auth.signOut();
    } catch (_) {}
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    state = const AuthState(isAuthenticated: false);
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-not-found':
      case 'invalid-credential':
        return 'Invalid email or password';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'An account with this email already exists';
      case 'weak-password':
        return 'Password is too weak (use at least 6 characters)';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'network-request-failed':
        return 'No internet connection';
      default:
        return e.message ?? 'Authentication failed';
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
